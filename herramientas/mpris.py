import dbus, dbus.service, dbus.mainloop.glib, sys, time, os
from gi.repository import GLib
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True); b = dbus.SessionBus(); n = dbus.service.BusName('org.mpris.MediaPlayer2.prueba', b); R='org.mpris.MediaPlayer2'; P=R+'.Player'
class J(dbus.service.Object):
    st='Playing'; t0=time.time()-47; i=0; T=[('Lluvia en el valle','Los Pinos','Noches de cabaña'),('Aurora','Marea Alta','Norte')]
    def pos(s): return dbus.Int64(int((time.time()-s.t0)*1e6))
    def pl(s):
        t=s.T[s.i%2]; return {'PlaybackStatus':s.st,'LoopStatus':'None','Shuffle':False,'Rate':1.0,'MinimumRate':1.0,'MaximumRate':1.0,'Volume':1.0,'Position':s.pos(),'CanGoNext':True,'CanGoPrevious':True,'CanPlay':True,'CanPause':True,'CanSeek':True,'CanControl':True,'Metadata':dbus.Dictionary({'mpris:trackid':dbus.ObjectPath('/t/%d'%s.i),'mpris:length':dbus.Int64(214000000),'mpris:artUrl':'file://'+os.path.expanduser('~/Pictures/Fondos/Nebula/valle-atardecer.png'),'xesam:title':t[0],'xesam:artist':dbus.Array([t[1]],signature='s'),'xesam:album':t[2]},signature='sv')}
    def ro(s): return {'CanQuit':False,'CanRaise':False,'HasTrackList':False,'Identity':'Prueba','DesktopEntry':'org.kde.elisa','SupportedUriSchemes':dbus.Array([],signature='s'),'SupportedMimeTypes':dbus.Array([],signature='s')}
    @dbus.service.method('org.freedesktop.DBus.Properties',in_signature='ss',out_signature='v')
    def Get(s,i,p): return (s.pl() if i==P else s.ro())[p]
    @dbus.service.method('org.freedesktop.DBus.Properties',in_signature='s',out_signature='a{sv}')
    def GetAll(s,i): return s.pl() if i==P else s.ro()
    @dbus.service.signal('org.freedesktop.DBus.Properties',signature='sa{sv}as')
    def PropertiesChanged(s,i,c,v): pass
    def avisa(s): s.PropertiesChanged(P,s.pl(),[])
    @dbus.service.method(P)
    def PlayPause(s): s.st='Paused' if s.st=='Playing' else 'Playing'; s.avisa()
    @dbus.service.method(P)
    def Next(s): s.i+=1; s.t0=time.time(); s.avisa()
    @dbus.service.method(P)
    def Previous(s): s.i-=1; s.t0=time.time(); s.avisa()
J(b,'/org/mpris/MediaPlayer2'); GLib.timeout_add_seconds(int(sys.argv[1]),lambda: loop.quit()); loop=GLib.MainLoop(); loop.run()
