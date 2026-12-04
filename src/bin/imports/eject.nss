// Puts Eject under More options instead of at the top of the drive menu.
// ContextShell Settings turns this on and off (Menu > Eject under More options).
modify(where=this.id==id.eject pos=1 menu=title.more_options)
