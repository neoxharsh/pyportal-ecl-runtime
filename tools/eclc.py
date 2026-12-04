#!/usr/bin/env python3
"""ECL v0.1 compiler. Compiles a small structured language to ECL1 bytecode."""
import argparse, ast, math, re, struct, pathlib, sys
TOK = re.compile(r'\s*(?:(\d+\.\d+)|(\d+)|([A-Za-z_][A-Za-z0-9_]*)|("(?:\\.|[^"\\])*")|(==|!=|<=|>=|[{}()=+*/%<>!,;.-]))')
class CompileError(Exception): pass
class Compiler:
    OPS={'+' : 4, '-' : 5, '*' : 6, '/' : 7, '%' : 8, '==' : 9, '!=' : 10, '<' : 11, '<=' : 12, '>' : 13, '>=' : 14}
    def __init__(self, text):
        text = re.sub(r'//[^\n]*', '', text)
        self.t=[]; pos=0
        while pos<len(text):
            m=TOK.match(text,pos)
            if not m:
                if text[pos:].strip()=='' : break
                raise CompileError(f'Unexpected character at {pos}: {text[pos:pos+12]!r}')
            decimal, num, ident, string, sym=m.groups(); self.t.append(('float',decimal) if decimal else ('num',int(num)) if num else ('id',ident) if ident else ('str',string) if string else ('sym',sym)); pos=m.end()
        self.i=0; self.code=bytearray(); self.vars={}; self.labels=[]
    def peek(self): return self.t[self.i] if self.i<len(self.t) else ('eof',None)
    def take(self, value=None):
        t=self.peek()
        if value is not None and t[1]!=value: raise CompileError(f'Expected {value!r}, got {t[1]!r}')
        self.i+=1; return t
    def emit(self, op): self.code.append(op)
    def i32(self, n): self.code.extend(struct.pack('<i',n))
    def f32(self, n):
        value=float(n)
        try: encoded=struct.pack('<f',value)
        except OverflowError: raise CompileError('Float literal is outside the single-precision range')
        if not math.isfinite(struct.unpack('<f',encoded)[0]): raise CompileError('Float literal is outside the single-precision range')
        self.code.extend(encoded)
    def patch(self, at, target): self.code[at:at+4]=struct.pack('<i',target)
    def var(self,name):
        if name not in self.vars:
            if len(self.vars)>=64: raise CompileError('Maximum 64 variables')
            self.vars[name]=len(self.vars)
        return self.vars[name]
    def expr(self, minp=0):
        t=self.take()
        if t[0]=='num': self.emit(1); self.i32(t[1])
        elif t[0]=='float': self.emit(115); self.f32(t[1])
        elif t[0]=='str': raise CompileError('Strings are only supported by screen_text(x, y, "text")')
        elif t[1] in ('BLACK','WHITE','RED','GREEN','BLUE','YELLOW','CYAN','MAGENTA','A0','A1','A2','A3','A4','A5','A6','A7'):
            color={'BLACK':0x0000,'WHITE':0xffff,'RED':0xf800,'GREEN':0x07e0,'BLUE':0x001f,'YELLOW':0xffe0,'CYAN':0x07ff,'MAGENTA':0xf81f,
                   'A0':14,'A1':15,'A2':16,'A3':17,'A4':18,'A5':19,'A6':20,'A7':21}[t[1]]
            self.emit(1); self.i32(color)
        elif t[1] in ('true','HIGH','OUTPUT'): self.emit(1); self.i32(1)
        elif t[1] in ('false','LOW','INPUT'): self.emit(1); self.i32(0)
        elif t[1] in ('-','!'):
            self.expr(7); self.emit(15 if t[1]=='-' else 16)
        elif t[1]=='(':
            self.expr(); self.take(')')
        elif t[0]=='id':
            name=t[1]
            if self.peek()[1]=='(':
                self.take('(')
                if name in ('touch_pressed','touch_just_pressed','touch_dragging','touch_released','wifi_image_error','touch_x','touch_y','app_count','time_ms','touch_raw_x','touch_raw_y','temperature_centi_c','wifi_connected','wifi_http_status','wifi_http_bytes','touch_calibration_reload','file_write_ok','serial_available','serial_read','wifi_network_count','usb_serial_available','usb_serial_read','keyboard_read','screen_width','screen_height','wifi_weather_temperature','wifi_weather_humidity','wifi_weather_code','wifi_http_done','wifi_http_body_size','ntp_epoch','ble_begin','ble_connected','ble_available','ble_read','ble_scan_start','ble_scan_count'):
                    self.take(')'); self.emit({'touch_pressed':31,'touch_x':32,'touch_y':33,'app_count':35,'time_ms':38,'touch_raw_x':44,'touch_raw_y':45,'temperature_centi_c':55,'wifi_connected':57,'wifi_http_status':64,'wifi_http_bytes':65,'touch_calibration_reload':66,'file_write_ok':78,'serial_available':83,'serial_read':84,'wifi_network_count':93,'usb_serial_available':95,'usb_serial_read':96,'keyboard_read':100,'screen_width':102,'screen_height':103,'wifi_weather_temperature':105,'wifi_weather_humidity':106,'wifi_weather_code':107,'wifi_http_done':108,'ntp_epoch':113,'touch_just_pressed':117,'touch_dragging':118,'touch_released':119,'wifi_image_error':120,'ble_begin':121,'ble_connected':123,'ble_available':124,'ble_read':125,'ble_scan_start':127,'ble_scan_count':129,'wifi_http_body_size':137}[name])
                elif name == 'gpio_read':
                    self.expr(); self.take(')'); self.emit(21)
                elif name == 'i2c_probe':
                    self.expr(); self.take(')'); self.emit(81)
                elif name in ('i2c_read','spi_transfer'):
                    self.expr()
                    if name == 'i2c_read': self.take(','); self.expr()
                    self.take(')'); self.emit(79 if name == 'i2c_read' else 88)
                elif name == 'i2c_write':
                    self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(80)
                elif name == 'pulse_in':
                    self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(91)
                elif name == 'ui_button':
                    self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(',')
                    label=self.take()
                    if label[0] != 'str': raise CompileError('ui_button expects a quoted label')
                    data=ast.literal_eval(label[1]).encode('utf-8')
                    if not data or b'\0' in data or len(data)+1>255: raise CompileError('UI button label must be 1 to 254 UTF-8 bytes')
                    self.take(')'); self.emit(109); self.code.append(len(data)+1); self.code.extend(data); self.code.append(0)
                elif name == 'ui_slider':
                    self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(110)
                elif name == 'wifi_image_get':
                    host=self.take()
                    if host[0] != 'str': raise CompileError('wifi_image_get expects a quoted host')
                    host_data=ast.literal_eval(host[1]).encode('utf-8')
                    self.take(','); path=self.take()
                    if path[0] != 'str': raise CompileError('wifi_image_get expects a quoted path')
                    path_data=ast.literal_eval(path[1]).encode('utf-8')
                    self.take(')')
                    if not host_data or not path_data or b'\0' in host_data or b'\0' in path_data or len(host_data)+1>255 or len(path_data)+1>255:
                        raise CompileError('Image host/path must be 1 to 254 UTF-8 bytes')
                    self.emit(133); self.code.append(len(host_data)+1); self.code.extend(host_data); self.code.append(0); self.code.append(len(path_data)+1); self.code.extend(path_data); self.code.append(0)
                elif name == 'wifi_http_body_byte':
                    self.expr(); self.take(')'); self.emit(138)
                elif name in ('json_number','json_bool','json_string_length'):
                    key=self.take()
                    if key[0] != 'str': raise CompileError(f'{name} expects a quoted JSON key')
                    key_data=ast.literal_eval(key[1]).encode('utf-8')
                    if not key_data or b'\0' in key_data or len(key_data)+1>255: raise CompileError('JSON keys must be 1 to 254 UTF-8 bytes')
                    self.take(')'); self.emit({'json_number':139,'json_bool':140,'json_string_length':141}[name]); self.code.append(len(key_data)+1); self.code.extend(key_data); self.code.append(0)
                elif name == 'json_string_byte':
                    key=self.take()
                    if key[0] != 'str': raise CompileError('json_string_byte expects a quoted JSON key')
                    key_data=ast.literal_eval(key[1]).encode('utf-8')
                    if not key_data or b'\0' in key_data or len(key_data)+1>255: raise CompileError('JSON keys must be 1 to 254 UTF-8 bytes')
                    self.take(','); self.expr(); self.take(')'); self.emit(142); self.code.append(len(key_data)+1); self.code.extend(key_data); self.code.append(0)
                elif name in ('folder_count','app_count_in','launcher_state_get','folder_valid','folder_parent'):
                    self.expr(); self.take(')'); self.emit({'folder_count':67,'app_count_in':71,'launcher_state_get':74,'folder_valid':76,'folder_parent':77}[name])
                elif name == 'folder_id':
                    self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(68)
                elif name in ('file_size','file_read_byte'):
                    path_token=self.take()
                    if path_token[0] != 'str': raise CompileError(f'{name} expects a quoted path')
                    path=ast.literal_eval(path_token[1]).encode('utf-8')
                    if not path or b'\0' in path or len(path)+1>255: raise CompileError('File path must be 1 to 254 UTF-8 bytes')
                    if name == 'file_read_byte':
                        self.take(','); self.expr()
                    self.take(')'); self.emit(61 if name=='file_size' else 62)
                    self.code.append(len(path)+1); self.code.extend(path); self.code.append(0)
                elif name == 'random':
                    self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(48)
                elif name in ('analog_read','array_read'):
                    self.expr(); self.take(')'); self.emit(49 if name == 'analog_read' else 46)
                else:
                    self.expr(); self.take(')')
                    if name!='read': raise CompileError('Unknown expression function')
                    self.emit(21)
            else: self.emit(2); self.code.append(self.var(name))
        else: raise CompileError(f'Unexpected expression token {t[1]!r}')
        prec={'==':1,'!=':1,'<':1,'<=':1,'>':1,'>=':1,'+':2,'-':2,'*':3,'/':3,'%':3}
        while self.peek()[1] in prec and prec[self.peek()[1]]>=minp:
            op=self.take()[1]; p=prec[op]; self.expr(p+1); self.emit(self.OPS[op])
    def block(self):
        self.take('{')
        while self.peek()[1]!='}':
            if self.peek()[0]=='eof': raise CompileError('Missing }')
            self.stmt()
        self.take('}')
    def stmt(self):
        t=self.take()
        if t[1] in ('let','var'):
            name=self.take()[1]; self.take('='); self.expr(); self.emit(3); self.code.append(self.var(name))
        elif t[0]=='id' and t[1]=='if':
            self.expr(); self.emit(18); p=len(self.code); self.i32(0); self.block();
            if self.peek()[1]=='else':
                self.take('else'); self.emit(17); q=len(self.code); self.i32(0); self.patch(p,len(self.code)); self.block(); self.patch(q,len(self.code))
            else: self.patch(p,len(self.code))
        elif t[0]=='id' and t[1]=='while':
            start=len(self.code); self.expr(); self.emit(18); p=len(self.code); self.i32(0); self.block(); self.emit(17); self.i32(start); self.patch(p,len(self.code))
        elif t[0]=='id' and t[1] in ('gpio_mode','gpio_write'):
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(19 if t[1]=='gpio_mode' else 20)
        elif t[0]=='id' and t[1] in ('serial_begin','serial_write'):
            self.take('('); self.expr(); self.take(')'); self.emit(82 if t[1]=='serial_begin' else 85)
        elif t[0]=='id' and t[1] in ('spi_begin','spi_select','analog_write'):
            name=t[1]; self.take('('); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit({'spi_begin':86,'spi_select':87,'analog_write':90}[name])
        elif t[0]=='id' and t[1]=='spi_end':
            self.take('('); self.take(')'); self.emit(89)
        elif t[0]=='id' and t[1]=='screen_clear':
            self.take('('); self.expr(); self.take(')'); self.emit(25)
        elif t[0]=='id' and t[1]=='screen_text':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(',')
            token=self.take()
            if token[0] != 'str': raise CompileError('screen_text expects a quoted string as its third argument')
            value=ast.literal_eval(token[1])
            encoded=value.encode('utf-8')
            if b'\0' in encoded: raise CompileError('screen_text strings cannot contain NUL characters')
            if len(encoded)+1 > 255: raise CompileError('screen_text strings must be at most 254 UTF-8 bytes')
            self.take(')'); self.emit(26); self.code.append(len(encoded)+1); self.code.extend(encoded); self.code.append(0)
        elif t[0]=='id' and t[1]=='screen_number':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(63)
        elif t[0]=='id' and t[1]=='screen_float':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(116)
        elif t[0]=='id' and t[1]=='screen_rect':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(27)
        elif t[0]=='id' and t[1]=='screen_circle':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(28)
        elif t[0]=='id' and t[1]=='screen_line':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(29)
        elif t[0]=='id' and t[1]=='screen_text_color':
            self.take('('); self.expr(); self.take(')'); self.emit(30)
        elif t[0]=='id' and t[1]=='screen_text_size':
            self.take('('); self.expr(); self.take(')'); self.emit(39)
        elif t[0]=='id' and t[1] in ('file_write','file_append','file_write_number','file_append_number'):
            name=t[1]; self.take('(')
            path_token=self.take()
            if path_token[0] != 'str': raise CompileError(f'{name} expects a quoted path')
            path=ast.literal_eval(path_token[1]).encode('utf-8')
            if not path or b'\0' in path or len(path)+1 > 255: raise CompileError('File paths must be 1 to 254 UTF-8 bytes')
            self.take(',')
            if name in ('file_write','file_append'):
                text_token=self.take()
                if text_token[0] != 'str': raise CompileError(f'{name} expects quoted text')
                content=ast.literal_eval(text_token[1]).encode('utf-8')
                if b'\0' in content or len(content)+1 > 255: raise CompileError('File text must be at most 254 UTF-8 bytes')
                self.take(')')
                self.emit({'file_write':40,'file_append':41}[name]); self.code.append(len(path)+1); self.code.extend(path); self.code.append(0)
                self.code.append(len(content)+1); self.code.extend(content); self.code.append(0)
            else:
                self.expr(); self.take(')')
                self.emit({'file_write_number':42,'file_append_number':43}[name]); self.code.append(len(path)+1); self.code.extend(path); self.code.append(0)
        elif t[0]=='id' and t[1]=='array_write':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(47)
        elif t[0]=='id' and t[1] in ('neopixel_begin','neopixel_set','neopixel_show','speaker_tone','speaker_stop'):
            name=t[1]; self.take('(')
            if name in ('neopixel_show','speaker_stop'):
                self.take(')'); self.emit({'neopixel_show':52,'speaker_stop':54}[name])
            elif name in ('neopixel_begin','speaker_tone'):
                self.expr(); self.take(','); self.expr(); self.take(')'); self.emit({'neopixel_begin':50,'speaker_tone':53}[name])
            else:
                self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(51)
        elif t[0]=='id' and t[1]=='wifi_connect':
            self.take('('); self.take(')'); self.emit(56)
        elif t[0]=='id' and t[1]=='wifi_scan':
            self.take('('); self.take(')'); self.emit(92)
        elif t[0]=='id' and t[1]=='wifi_network_draw':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(94)
        elif t[0]=='id' and t[1] in ('usb_serial_write','screen_rotation','screen_brightness'):
            name=t[1]; self.take('('); self.expr(); self.take(')'); self.emit({'usb_serial_write':97,'screen_rotation':98,'screen_brightness':111}[name])
        elif t[0]=='id' and t[1]=='keyboard_show':
            self.take('('); self.take(')'); self.emit(99)
        elif t[0]=='id' and t[1]=='wifi_weather_get':
            self.take('('); self.take(')'); self.emit(104)
        elif t[0]=='id' and t[1]=='ntp_sync':
            self.take('('); self.take(')'); self.emit(112)
        elif t[0]=='id' and t[1] in ('ble_poll','ble_scan_stop'):
            name=t[1]; self.take('('); self.take(')'); self.emit({'ble_poll':122,'ble_scan_stop':128}[name])
        elif t[0]=='id' and t[1]=='ble_write':
            self.take('('); self.expr(); self.take(')'); self.emit(126); self.emit(24)
        elif t[0]=='id' and t[1]=='ble_scan_draw':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(130)
        elif t[0]=='id' and t[1]=='screen_char':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(101)
        elif t[0]=='id' and t[1]=='ui_button':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(',')
            label=self.take()
            if label[0] != 'str': raise CompileError('ui_button expects a quoted label')
            data=ast.literal_eval(label[1]).encode('utf-8')
            if not data or b'\0' in data or len(data)+1>255: raise CompileError('UI button label must be 1 to 254 UTF-8 bytes')
            self.take(')'); self.emit(109); self.code.append(len(data)+1); self.code.extend(data); self.code.append(0); self.emit(24)
        elif t[0]=='id' and t[1]=='ui_slider':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(110); self.emit(24)
        elif t[0]=='id' and t[1] in ('wifi_http_get','wifi_https_get'):
            self.take('('); host=self.take();
            if host[0] != 'str': raise CompileError(f'{t[1]} expects a quoted host')
            host_data=ast.literal_eval(host[1]).encode('utf-8')
            self.take(','); path=self.take()
            if path[0] != 'str': raise CompileError(f'{t[1]} expects a quoted path')
            path_data=ast.literal_eval(path[1]).encode('utf-8')
            self.take(')')
            if not host_data or not path_data or b'\0' in host_data or b'\0' in path_data or len(host_data)+1>255 or len(path_data)+1>255:
                raise CompileError('HTTP host/path must be 1 to 254 UTF-8 bytes')
            self.emit(58 if t[1]=='wifi_http_get' else 134); self.code.append(len(host_data)+1); self.code.extend(host_data); self.code.append(0); self.code.append(len(path_data)+1); self.code.extend(path_data); self.code.append(0)
        elif t[0]=='id' and t[1] in ('wifi_http_post','wifi_https_post'):
            name=t[1]; self.take('('); fields=[]
            for index in range(3):
                token=self.take()
                if token[0] != 'str': raise CompileError(f'{name} expects quoted host, path, and body')
                data=ast.literal_eval(token[1]).encode('utf-8')
                if not data or b'\0' in data or len(data)+1>255: raise CompileError('HTTP POST fields must be 1 to 254 UTF-8 bytes')
                fields.append(data)
                if index < 2: self.take(',')
            self.take(')'); self.emit(135 if name=='wifi_http_post' else 136)
            for data in fields: self.code.append(len(data)+1); self.code.extend(data); self.code.append(0)
        elif t[0]=='id' and t[1]=='wifi_image_get':
            self.take('('); host=self.take()
            if host[0] != 'str': raise CompileError('wifi_image_get expects a quoted host')
            host_data=ast.literal_eval(host[1]).encode('utf-8')
            self.take(','); path=self.take()
            if path[0] != 'str': raise CompileError('wifi_image_get expects a quoted path')
            path_data=ast.literal_eval(path[1]).encode('utf-8')
            self.take(')')
            if not host_data or not path_data or b'\0' in host_data or b'\0' in path_data or len(host_data)+1>255 or len(path_data)+1>255:
                raise CompileError('Image host/path must be 1 to 254 UTF-8 bytes')
            self.emit(133); self.code.append(len(host_data)+1); self.code.extend(host_data); self.code.append(0); self.code.append(len(path_data)+1); self.code.extend(path_data); self.code.append(0); self.emit(24)
        elif t[0]=='id' and t[1] in ('image_bmp','image_png'):
            name=t[1]; self.take('('); token=self.take()
            if token[0] != 'str': raise CompileError(f'{name} expects a quoted path')
            path=ast.literal_eval(token[1]).encode('utf-8')
            if not path or b'\0' in path or len(path)+1>255: raise CompileError('Image paths must be 1 to 254 UTF-8 bytes')
            self.take(','); self.expr(); self.take(','); self.expr(); self.take(')')
            self.emit(59 if name=='image_bmp' else 60); self.code.append(len(path)+1); self.code.extend(path); self.code.append(0)
        elif t[0]=='id' and t[1] in ('app_switch','app_run'):
            self.take('('); self.expr(); self.take(')'); self.emit(34)
        elif t[0]=='id' and t[1]=='app_draw':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(36)
        elif t[0]=='id' and t[1] in ('folder_draw','folder_title','app_draw_in','app_run_in'):
            name=t[1]; self.take('('); self.expr(); self.take(','); self.expr()
            if name == 'folder_title':
                self.take(','); self.expr()
            elif name in ('folder_draw','app_draw_in'):
                self.take(','); self.expr(); self.take(','); self.expr()
            self.take(')'); self.emit({'folder_draw':69,'folder_title':70,'app_draw_in':72,'app_run_in':73}[name])
        elif t[0]=='id' and t[1]=='launcher_state_set':
            self.take('('); self.expr(); self.take(','); self.expr(); self.take(')'); self.emit(75)
        elif t[0]=='id' and t[1]=='app_menu':
            self.take('('); self.take(')'); self.emit(37)
        elif t[0]=='id' and t[1]=='wait':
            self.take('('); self.expr(); self.take(')'); self.emit(22)
        elif t[0]=='id' and t[1]=='print':
            self.take('('); self.expr(); self.take(')'); self.emit(23)
        elif t[0]=='id':
            name=t[1]; self.take('='); self.expr(); self.emit(3); self.code.append(self.var(name))
        else: raise CompileError(f'Unknown statement starting with {t[1]!r}')
        if self.peek()[1]==';': self.take(';')
    def compile(self):
        while self.peek()[0]!='eof': self.stmt()
        self.emit(0)
        return b'ECL1'+struct.pack('<I',len(self.code))+self.code

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('source'); ap.add_argument('-o','--output'); a=ap.parse_args()
    src=pathlib.Path(a.source); out=pathlib.Path(a.output) if a.output else src.with_suffix('.ecb')
    try: blob=Compiler(src.read_text()).compile(); out.write_bytes(blob); print(f'{out}: {len(blob)} bytes')
    except (CompileError, OSError) as e: print(f'eclc: {e}',file=sys.stderr); return 1
    return 0
if __name__=='__main__': raise SystemExit(main())
