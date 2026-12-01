<?xml version='1.0' encoding='UTF-8'?>
<Project Type="Project" LVVersion="26008000">
	<Property Name="NI.LV.All.SourceOnly" Type="Bool">true</Property>
	<Property Name="NI.Project.Description" Type="Str">128채널 AI 측정(cDAQ-9178 x2, NI 9203 x16), 표시, 상·하한 점멸, 선택 채널 TDMS 저장 - Ver2 (회사 공통 폴더 구조 v0.6.1)</Property>
	<Item Name="My Computer" Type="My Computer">
		<Property Name="server.app.propertiesEnabled" Type="Bool">true</Property>
		<Property Name="server.control.propertiesEnabled" Type="Bool">true</Property>
		<Property Name="server.tcp.enabled" Type="Bool">false</Property>
		<Property Name="server.tcp.port" Type="Int">0</Property>
		<Property Name="server.tcp.serviceName" Type="Str">My Computer/VI Server</Property>
		<Property Name="server.tcp.serviceName.default" Type="Str">My Computer/VI Server</Property>
		<Property Name="server.vi.callsEnabled" Type="Bool">true</Property>
		<Property Name="server.vi.propertiesEnabled" Type="Bool">true</Property>
		<Property Name="specify.custom.address" Type="Bool">false</Property>
		<Item Name="VIs" Type="Folder">
			<Item Name="Controls" Type="Folder">
				<Item Name="(Ctrl)AI_Settings.ctl" Type="VI" URL="../VIs/Controls/(Ctrl)AI_Settings.ctl"/>
				<Item Name="(Ctrl)Ch_Config.ctl" Type="VI" URL="../VIs/Controls/(Ctrl)Ch_Config.ctl"/>
				<Item Name="(Ctrl)DAQ_Cmd.ctl" Type="VI" URL="../VIs/Controls/(Ctrl)DAQ_Cmd.ctl"/>
				<Item Name="(Ctrl)Log_Cmd.ctl" Type="VI" URL="../VIs/Controls/(Ctrl)Log_Cmd.ctl"/>
				<Item Name="(Ctrl)Main_State.ctl" Type="VI" URL="../VIs/Controls/(Ctrl)Main_State.ctl"/>
			</Item>
			<Item Name="Instruments" Type="Folder">
				<Item Name="(Instr)DAQ_Create_Tasks.vi" Type="VI" URL="../VIs/Instruments/(Instr)DAQ_Create_Tasks.vi"/>
				<Item Name="(Instr)DAQ_Read.vi" Type="VI" URL="../VIs/Instruments/(Instr)DAQ_Read.vi"/>
				<Item Name="(Instr)TDMS_Logger.vi" Type="VI" URL="../VIs/Instruments/(Instr)TDMS_Logger.vi"/>
			</Item>
			<Item Name="Sub_VIs" Type="Folder">
				<Item Name="(SubVI)Acquire_Step.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Acquire_Step.vi"/>
				<Item Name="(SubVI)Default_Settings.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Default_Settings.vi"/>
				<Item Name="(SubVI)Graph_Popup.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Graph_Popup.vi"/>
				<Item Name="(SubVI)Launch_Graph_Popup.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Launch_Graph_Popup.vi"/>
				<Item Name="(SubVI)Limit_Check.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Limit_Check.vi"/>
				<Item Name="(SubVI)Scale_mA_to_EU.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Scale_mA_to_EU.vi"/>
				<Item Name="(SubVI)Select_Channels.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Select_Channels.vi"/>
				<Item Name="(SubVI)Settings_Dialog.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Settings_Dialog.vi"/>
				<Item Name="(SubVI)Shutdown_Cleanup.vi" Type="VI" URL="../VIs/Sub_VIs/(SubVI)Shutdown_Cleanup.vi"/>
			</Item>
			<Item Name="Test_VIs" Type="Folder">
				<Item Name="(TestVI)Acquire_Chain.vi" Type="VI" URL="../VIs/Test_VIs/(TestVI)Acquire_Chain.vi"/>
				<Item Name="(TestVI)Graph_Popup_Lifecycle.vi" Type="VI" URL="../VIs/Test_VIs/(TestVI)Graph_Popup_Lifecycle.vi"/>
				<Item Name="(TestVI)TDMS_Logger.vi" Type="VI" URL="../VIs/Test_VIs/(TestVI)TDMS_Logger.vi"/>
			</Item>
			<Item Name="Main.vi" Type="VI" URL="../VIs/Main.vi"/>
		</Item>
		<Item Name="Dependencies" Type="Dependencies"/>
		<Item Name="Build Specifications" Type="Build"/>
	</Item>
</Project>
