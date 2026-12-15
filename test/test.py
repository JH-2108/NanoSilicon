import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, Timer

PROGRAM = [
    0x20,
    0x2A,
    0xD0,
    0x90,
    0xC4,
    0x90,
    0x00,
    0xF0,
]

@cocotb.test()
async def test_jh8_cpu(dut):
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await ClockCycles(dut.clk, 3)

    await FallingEdge(dut.clk)
    dut.rst_n.value = 1
    dut.uio_in.value = 0x0A

    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    await FallingEdge(dut.clk)
    dut.uio_in.value = 0x02

    for byte in PROGRAM:
        await FallingEdge(dut.clk)
        dut.ui_in.value = byte
        dut.uio_in.value = 0x06

        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")

        await FallingEdge(dut.clk)
        dut.uio_in.value = 0x02

        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")

    await FallingEdge(dut.clk)
    dut.uio_in.value = 0

    await ClockCycles(dut.clk, 20)
    await Timer(1, unit="ns")

    pc = int(dut.uo_out.value)
    halted = int(dut.uio_out.value) & 1
    output_enable = int(dut.uio_oe.value)

    assert halted == 1
    assert output_enable == 1
    assert pc == 8