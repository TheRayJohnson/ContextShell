// modify items
// Remove items by identifiers
modify(mode=mode.multiple
	where=this.id(id.restore_previous_versions,id.cast_to_device)
	vis=vis.remove)

// Run with PowerShell (.ps1): hold Shift to run the script as administrator.
// Windows' own item can't be elevated, so it is replaced with one that runs the
// same command, starting in the script's folder.
modify(type='file' where=this.id==id.run_with_powershell vis=vis.remove)
item(mode='single' type='file' find='.ps1' pos=1
	title=id.run_with_powershell.title
	image=icon.run_with_powershell
	tip=["\xE1A7 Hold [SHIFT] to run as administrator", tip.info, 1.0]
	admin=key.shift()
	cmd='powershell.exe'
	args=`-NoLogo -Command "if((Get-ExecutionPolicy) -ne 'AllSigned') { Set-ExecutionPolicy -Scope Process Bypass }; Set-Location -LiteralPath '@str.replace(sel.dir, "'", "''")'; & '@str.replace(sel.path, "'", "''")'"`)

// Same for "Run with PowerShell 7", the item PowerShell 7's installer adds.
// Its title isn't translated, so it is matched by name.
modify(type='file' where=str.equals(this.name, "run with powershell 7") vis=vis.remove)
item(mode='single' type='file' find='.ps1' pos=2
	where=path.exists('@sys.prog\PowerShell\7\pwsh.exe')
	title='Run with PowerShell 7'
	image='@sys.prog\PowerShell\7\pwsh.exe'
	tip=["\xE1A7 Hold [SHIFT] to run as administrator", tip.info, 1.0]
	admin=key.shift()
	cmd='@sys.prog\PowerShell\7\pwsh.exe'
	args=`-NoLogo -Command "Set-Location -LiteralPath '@str.replace(sel.dir, "'", "''")'; & '@str.replace(sel.path, "'", "''")'"`)

modify(type="recyclebin" where=window.is_desktop and this.id==id.empty_recycle_bin pos=1 sep)

modify(find="unpin*" pos="bottom" menu="Pin/Unpin")
modify(find="pin*" pos="top" menu="Pin/Unpin")

modify(where=this.id==id.copy_as_path menu="file manage")
modify(type="dir.back|drive.back" where=this.id==id.customize_this_folder pos=1 sep="top" menu="file manage")

modify(where=str.equals(this.name, ["open in terminal", "open linux shell here"]) || this.id==id.open_powershell_window_here
	pos="bottom" menu="Terminal")

modify(mode=mode.multiple
	where=this.id(
		id.send_to,
		id.share,
		id.create_shortcut,
		id.set_as_desktop_background,
		id.rotate_left,
		id.rotate_right,
		id.map_network_drive,
		id.disconnect_network_drive,
		id.format,
		id.give_access_to,
		id.include_in_library,
		id.print
	)
	pos=1 menu=title.more_options)
