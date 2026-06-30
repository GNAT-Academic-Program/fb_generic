with System;
with Bitmap;   use Bitmap;
with DC_Types; use DC_Types;

package FB_Types is
   pragma Pure;

   type Wait_Mode is (Polling, Interrupt);

   --  Per-layer double-buffer state.
   --  Local to fb_generic — this is buffer management state, not peripheral state.
   type Layer_State is record
      Is_Initialized : Boolean        := False;
      Format         : Pixel_Format   := ARGB8888;
      X, Y           : Natural        := 0;
      W, H           : Positive       := 1;
      Buffer_0       : System.Address := System.Null_Address;
      Buffer_1       : System.Address := System.Null_Address;
      Hidden         : Natural        := 0;
      --  Hidden = 0: Buffer_0 is the off-screen (writable) buffer
      --  Hidden = 1: Buffer_1 is the off-screen (writable) buffer
   end record;

   type Layer_State_Array is array (LCD_Layer) of Layer_State;

   --  Map DC_Types.Pixel_Format to Bitmap.Bitmap_Color_Mode.
   --  DC_Types uses no prefix (ARGB8888), Bitmap uses underscore (ARGB_8888).
   function To_Color_Mode (F : Pixel_Format) return Bitmap_Color_Mode is
     (case F is
        when ARGB8888 => ARGB_8888,
        when RGB888   => RGB_888,
        when RGB565   => RGB_565,
        when ARGB1555 => ARGB_1555,
        when ARGB4444 => ARGB_4444,
        when L8       => L_8,
        when AL44     => AL_44,
        when AL88     => AL_88);

end FB_Types;
