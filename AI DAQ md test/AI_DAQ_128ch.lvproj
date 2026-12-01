<?xml version='1.0' encoding='UTF-8'?>
<Project Type="Project" LVVersion="26008000">
	<Property Name="NI.LV.All.SourceOnly" Type="Bool">false</Property>
	<Property Name="NI.Project.Description" Type="Str">128-channel AI (2x cDAQ-9178, 16x NI 9203) measurement, display and TDMS logging.</Property>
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
		<Item Name="Controls" Type="Folder">
			<Item Name="AI_Settings.ctl" Type="VI" URL="../Controls/AI_Settings.ctl"/>
			<Item Name="Ch_Config.ctl" Type="VI" URL="../Controls/Ch_Config.ctl"/>
			<Item Name="DAQ_Cmd.ctl" Type="VI" URL="../Controls/DAQ_Cmd.ctl"/>
			<Item Name="Log_Cmd.ctl" Type="VI" URL="../Controls/Log_Cmd.ctl"/>
			<Item Name="Main_State.ctl" Type="VI" URL="../Controls/Main_State.ctl"/>
		</Item>
		<Item Name="SubVIs" Type="Folder">
			<Item Name="Acquire_Step.vi" Type="VI" URL="../SubVIs/Acquire_Step.vi"/>
			<Item Name="DAQ_Create_Tasks.vi" Type="VI" URL="../SubVIs/DAQ_Create_Tasks.vi"/>
			<Item Name="DAQ_Read.vi" Type="VI" URL="../SubVIs/DAQ_Read.vi"/>
			<Item Name="Graph_Popup.vi" Type="VI" URL="../SubVIs/Graph_Popup.vi"/>
			<Item Name="Limit_Check.vi" Type="VI" URL="../SubVIs/Limit_Check.vi"/>
			<Item Name="Scale_mA_to_EU.vi" Type="VI" URL="../SubVIs/Scale_mA_to_EU.vi"/>
			<Item Name="Select_Channels.vi" Type="VI" URL="../SubVIs/Select_Channels.vi"/>
			<Item Name="Settings_Dialog.vi" Type="VI" URL="../SubVIs/Settings_Dialog.vi"/>
			<Item Name="TDMS_Logger.vi" Type="VI" URL="../SubVIs/TDMS_Logger.vi"/>
		</Item>
		<Item Name="Main.vi" Type="VI" URL="../Main.vi"/>
		<Item Name="Dependencies" Type="Dependencies"/>
		<Item Name="Build Specifications" Type="Build"/>
	</Item>
</Project>
