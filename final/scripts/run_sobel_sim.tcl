open_project D:/xilinx/final/final.xpr

if {[llength [get_files -quiet D:/Legion/Downloads/教学资料/06课：基于Sobel\ 算子边缘检测的FPGA\ 算法/课程设计_完整方案/src/bram_sdp.v]] == 0} {
    add_files -fileset sources_1 {D:/Legion/Downloads/教学资料/06课：基于Sobel 算子边缘检测的FPGA 算法/课程设计_完整方案/src/bram_sdp.v}
}

set_property top tb_sobel [get_filesets sim_1]
set_property top_lib xil_defaultlib [get_filesets sim_1]
update_compile_order -fileset sim_1

launch_simulation -simset sim_1 -mode behavioral
run 100 us

puts "Sobel simulation finished. Open D:/xilinx/final/waveforms/sobel_core_wave.wcfg in the waveform window for the report view."
