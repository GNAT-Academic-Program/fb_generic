with MT;       use MT;
with System;
with Bitmap;   use Bitmap;
with DC_Types; use DC_Types;
with FB_Types; use FB_Types;

generic
   LCD_Width  : Positive;
   LCD_Height : Positive;
   Swapped    : Boolean := False;

   with procedure DC_Layer_Init
     (Layer          : LCD_Layer;
      Format         : Pixel_Format;
      Buffer         : System.Address;
      X, Y           : Natural;
      W, H           : Positive;
      Constant_Alpha : UInt8;
      BF             : Blending_Factor);
   with function DC_Get_Frame_Buffer
     (Layer : LCD_Layer)
      return System.Address;

   with function Driver_Reserve
     (Amount : UInt32;
      Align  : UInt32 := Standard'Maximum_Alignment)
      return System.Address;

   with procedure Driver_Fill
     (Addr  : System.Address;
      Size  : UInt32;
      Value : UInt8 := 0);
   --  Fill Size bytes starting at Addr with Value.
   --  Called immediately after buffer allocation to clear uninitialized SDRAM.

   --  Access to layer state managed by fb_control
   with function  Get_Layers return Layer_State_Array;
   with procedure Set_Layer (Layer : LCD_Layer; State : Layer_State);

package FB_Data is

   procedure Initialize_Layer
     (Layer  : LCD_Layer;
      Format : Pixel_Format;
      X      : Natural  := 0;
      Y      : Natural  := 0;
      Width  : Positive := LCD_Width;
      Height : Positive := LCD_Height);
   --  Allocate two SDRAM buffers and configure the DC layer.

   function Initialized       (Layer : LCD_Layer) return Boolean;
   function Get_Hidden_Buffer (Layer : LCD_Layer) return Bitmap_Buffer;
   function Get_Color_Mode    (Layer : LCD_Layer) return Bitmap_Color_Mode;
   function Get_Pixel_Size    (Layer : LCD_Layer) return Positive;

end FB_Data;
