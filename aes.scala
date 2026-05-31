package riscvconsole.devices.aes

import chisel3._
import chisel3.util._
import freechips.rocketchip.config.{Field, Parameters}
import freechips.rocketchip.diplomacy._
import freechips.rocketchip.regmapper._
import freechips.rocketchip.subsystem.{Attachable, BaseSubsystem, PBUS, TLBusWrapperLocation}
import freechips.rocketchip.tilelink._

case class AESParams(address: BigInt)

class AES extends BlackBox with HasBlackBoxResource {
  override def desiredName = "AES"

  val io = IO(new Bundle {
    val clk   = Input(Clock())
    val rst   = Input(Bool())   // RTL AES reset active-low
    val start = Input(Bool())

    // Load encrypt SBOX byte
    val sbox_we    = Input(Bool())
    val sbox_addr  = Input(UInt(8.W))
    val sbox_wdata = Input(UInt(8.W))

    // Load inverse SBOX byte
    val inv_sbox_we    = Input(Bool())
    val inv_sbox_addr  = Input(UInt(8.W))
    val inv_sbox_wdata = Input(UInt(8.W))

    val key_e   = Input(UInt(128.W))
    val plain_t = Input(UInt(128.W))

    val data_out  = Output(UInt(128.W))
    val data_de   = Output(UInt(128.W))
    val aes_valid = Output(Bool())
    val valid_de  = Output(Bool())
    val ready_de  = Output(Bool())
    val ready_o   = Output(Bool())
  })

  addResource("/AES/SBOX_pkg.sv")
  addResource("/AES/MATRIX_pkg.sv")
  addResource("/AES/Trans.sv")
  addResource("/AES/SubBytes.sv")
  addResource("/AES/MixColumns.sv")
  addResource("/AES/LRound.sv")
  addResource("/AES/Key_Expansion.sv")
  addResource("/AES/Inv_SubBytes.sv")
  addResource("/AES/Inv_MixColumns.sv")
  addResource("/AES/Inv_LRound.sv")
  addResource("/AES/HANDSHAKE.sv")
  addResource("/AES/Expand_round.sv")
  addResource("/AES/EN_DECRYPT.sv")
  addResource("/AES/Encrypt_AES.sv")
  addResource("/AES/DECRYPT_HS.sv")
  addResource("/AES/Decrypt_AES.sv")
  addResource("/AES/CREATE_KEY.sv")
  addResource("/AES/AES.sv")
}

class AESIO extends Bundle

object AESRegs {
  val status     = 0x00
  val start      = 0x04
  val soft_reset = 0x08
  val clear_done = 0x0C

  val key_base   = 0x20
  val text_base  = 0x30
  val enc_base   = 0x40
  val dec_base   = 0x50

  // Write addr/data, then write 1 to *_write to generate 1-cycle WE pulse.
  val sbox_addr      = 0x100
  val sbox_data      = 0x104
  val sbox_write     = 0x108

  val inv_sbox_addr  = 0x110
  val inv_sbox_data  = 0x114
  val inv_sbox_write = 0x118
}

abstract class AESmod(busBytes: Int, val c: AESParams)(implicit p: Parameters)
  extends IORegisterRouter(
    RegisterRouterParams(
      name      = "aes",
      compat    = Seq("console,aes0"),
      base      = c.address,
      beatBytes = busBytes
    ),
    new AESIO
  ) {

  lazy val module = new LazyModuleImp(this) {
    val io = IO(new AESIO)

    val mod = Module(new AES)

    val key0 = RegInit(0.U(32.W)); val key1 = RegInit(0.U(32.W))
    val key2 = RegInit(0.U(32.W)); val key3 = RegInit(0.U(32.W))

    val txt0 = RegInit(0.U(32.W)); val txt1 = RegInit(0.U(32.W))
    val txt2 = RegInit(0.U(32.W)); val txt3 = RegInit(0.U(32.W))

    val keyCat = Cat(key3, key2, key1, key0)
    val txtCat = Cat(txt3, txt2, txt1, txt0)

    val sboxAddrR  = RegInit(0.U(8.W))
    val sboxDataR  = RegInit(0.U(8.W))
    val sboxWeReqR = RegInit(false.B)

    val invSboxAddrR  = RegInit(0.U(8.W))
    val invSboxDataR  = RegInit(0.U(8.W))
    val invSboxWeReqR = RegInit(false.B)

    val sboxWePulse = WireDefault(false.B)
    when(sboxWeReqR) {
      sboxWePulse := true.B
      sboxWeReqR  := false.B
    }

    val invSboxWePulse = WireDefault(false.B)
    when(invSboxWeReqR) {
      invSboxWePulse := true.B
      invSboxWeReqR  := false.B
    }

    val softResetR = RegInit(false.B)

    val startReqR  = RegInit(false.B)
    val startPulse = WireDefault(false.B)

    when(startReqR) {
      startPulse := true.B
      startReqR  := false.B
    }

    val clearDoneReqR = RegInit(false.B)

    mod.io.clk   := clock
    mod.io.rst   := !(reset.asBool || softResetR) // AES RTL reset active-low
    mod.io.start := startPulse

    mod.io.sbox_we    := sboxWePulse
    mod.io.sbox_addr  := sboxAddrR
    mod.io.sbox_wdata := sboxDataR

    mod.io.inv_sbox_we    := invSboxWePulse
    mod.io.inv_sbox_addr  := invSboxAddrR
    mod.io.inv_sbox_wdata := invSboxDataR

    mod.io.key_e   := keyCat
    mod.io.plain_t := txtCat

    val encR = RegInit(0.U(128.W))
    val decR = RegInit(0.U(128.W))

    val busyR    = RegInit(false.B)
    val encDoneR = RegInit(false.B)
    val decDoneR = RegInit(false.B)

    when(softResetR) {
      encR     := 0.U
      decR     := 0.U
      busyR    := false.B
      encDoneR := false.B
      decDoneR := false.B
    } .otherwise {
      when(startPulse) {
        busyR    := true.B
        encDoneR := false.B
        decDoneR := false.B
      }

      when(mod.io.aes_valid) {
        encR     := mod.io.data_out
        encDoneR := true.B
      }

      when(mod.io.valid_de) {
        decR     := mod.io.data_de
        decDoneR := true.B
        busyR    := false.B
      }

      when(clearDoneReqR) {
        encDoneR := false.B
        decDoneR := false.B
        clearDoneReqR := false.B
      }
    }

    private def ro128(base: Int, data: UInt): Seq[(Int, Seq[RegField])] = Seq(
      (base + 0x00) -> Seq(RegField.r(32, data(31, 0))),
      (base + 0x04) -> Seq(RegField.r(32, data(63, 32))),
      (base + 0x08) -> Seq(RegField.r(32, data(95, 64))),
      (base + 0x0C) -> Seq(RegField.r(32, data(127, 96)))
    )

    regmap(
      (
        Seq(
          AESRegs.status -> Seq(
            RegField.r(1, busyR),
            RegField.r(1, encDoneR),
            RegField.r(1, decDoneR),
            RegField.r(1, mod.io.ready_o),
            RegField.r(1, mod.io.ready_de),
            RegField(27)
          ),

          AESRegs.start -> Seq(
            RegField(
              1,
              RegReadFn { _ => (true.B, 0.U(1.W)) },
              RegWriteFn { (valid, data) =>
                when(valid && data(0)) {
                  startReqR := true.B
                }
                true.B
              }
            ),
            RegField(31)
          ),

          AESRegs.soft_reset -> Seq(
            RegField(1, softResetR),
            RegField(31)
          ),

          AESRegs.clear_done -> Seq(
            RegField(
              1,
              RegReadFn { _ => (true.B, 0.U(1.W)) },
              RegWriteFn { (valid, data) =>
                when(valid && data(0)) {
                  clearDoneReqR := true.B
                }
                true.B
              }
            ),
            RegField(31)
          ),

          AESRegs.key_base  + 0x00 -> Seq(RegField(32, key0)),
          AESRegs.key_base  + 0x04 -> Seq(RegField(32, key1)),
          AESRegs.key_base  + 0x08 -> Seq(RegField(32, key2)),
          AESRegs.key_base  + 0x0C -> Seq(RegField(32, key3)),

          AESRegs.text_base + 0x00 -> Seq(RegField(32, txt0)),
          AESRegs.text_base + 0x04 -> Seq(RegField(32, txt1)),
          AESRegs.text_base + 0x08 -> Seq(RegField(32, txt2)),
          AESRegs.text_base + 0x0C -> Seq(RegField(32, txt3)),

          AESRegs.sbox_addr -> Seq(RegField(8, sboxAddrR), RegField(24)),
          AESRegs.sbox_data -> Seq(RegField(8, sboxDataR), RegField(24)),
          AESRegs.sbox_write -> Seq(
            RegField(
              1,
              RegReadFn { _ => (true.B, 0.U(1.W)) },
              RegWriteFn { (valid, data) =>
                when(valid && data(0)) {
                  sboxWeReqR := true.B
                }
                true.B
              }
            ),
            RegField(31)
          ),

          AESRegs.inv_sbox_addr -> Seq(RegField(8, invSboxAddrR), RegField(24)),
          AESRegs.inv_sbox_data -> Seq(RegField(8, invSboxDataR), RegField(24)),
          AESRegs.inv_sbox_write -> Seq(
            RegField(
              1,
              RegReadFn { _ => (true.B, 0.U(1.W)) },
              RegWriteFn { (valid, data) =>
                when(valid && data(0)) {
                  invSboxWeReqR := true.B
                }
                true.B
              }
            ),
            RegField(31)
          )
        )
        ++ ro128(AESRegs.enc_base, encR)
        ++ ro128(AESRegs.dec_base, decR)
      ): _*
    )
  }
}

class TLAES(busBytes: Int, params: AESParams)(implicit p: Parameters)
  extends AESmod(busBytes, params)
  with HasTLControlRegMap

case class AESAttachParams(
  aesparams: AESParams,
  controlWhere: TLBusWrapperLocation = PBUS
) {
  def attachTo(where: Attachable)(implicit p: Parameters): TLAES = {
    val bus = where.locateTLBusWrapper(controlWhere)
    val aes = LazyModule(new TLAES(bus.beatBytes, aesparams))
    aes.suggestName("aes")

    bus.coupleTo("aes") {
      aes.controlXing(NoCrossing) := TLFragmenter(bus.beatBytes, bus.blockBytes) := _
    }

    aes
  }
}

case object PeripheryAESKey extends Field[Seq[AESAttachParams]](Nil)

trait HasPeripheryAES { this: BaseSubsystem =>
  val aesNodes = p(PeripheryAESKey).map { ps =>
    val aes = ps.attachTo(this)
    aes.ioNode.makeSink()
  }
}

trait HasPeripheryAESBundle {
  val aes: Seq[AESIO]
}

trait HasPeripheryAESModuleImp extends LazyModuleImp with HasPeripheryAESBundle {
  val outer: HasPeripheryAES
  val aes = outer.aesNodes.zipWithIndex.map { case (n, i) =>
    n.makeIO()(ValName(s"aes_$i"))
  }
}
