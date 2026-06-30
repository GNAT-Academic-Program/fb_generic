with MT;       use MT;
with System;
with Bitmap;   use Bitmap;
with DC_Types; use DC_Types;
with FB_Types; use FB_Types;

generic
   LCD_Width  : Positive;
   LCD_Height : Positive;
   Swapped    : Boolean := False;

   --  DC control plane
   with procedure DC_Initialize;
   with function  DC_Is_Initialized return Boolean;
   with procedure DC_Set_Background (R, G, B : UInt8);
   with procedure DC_Reload (Mode : Reload_Mode);
   with procedure DC_Reload_Async;
   with procedure DC_Wait_For_Reload;
   with procedure DC_Set_Frame_Buffer
     (Layer : LCD_Layer;
      Addr  : System.Address);

   --  DC data plane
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

   --  SDRAM allocator
   with function Driver_Reserve
     (Amount : UInt32;
      Align  : UInt32 := Standard'Maximum_Alignment)
      return System.Address;

   with procedure Driver_Fill
     (Addr  : System.Address;
      Size  : UInt32;
      Value : UInt8 := 0);

package FB_Interface is

   procedure Initialize (Mode : Wait_Mode := Interrupt);

   procedure Initialize_Layer
     (Layer  : LCD_Layer;
      Format : Pixel_Format;
      X      : Natural  := 0;
      Y      : Natural  := 0;
      Width  : Positive := LCD_Width;
      Height : Positive := LCD_Height);

   function Initialized       (Layer : LCD_Layer) return Boolean;
   function Get_Hidden_Buffer (Layer : LCD_Layer) return Bitmap_Buffer;
   function Get_Color_Mode    (Layer : LCD_Layer) return Bitmap_Color_Mode;
   function Get_Pixel_Size    (Layer : LCD_Layer) return Positive;

   procedure Set_Background (R, G, B : UInt8);

   function Get_Width  return Positive;
   function Get_Height return Positive;
   function Is_Swapped return Boolean;

   procedure Update_Layer
     (Layer     : LCD_Layer;
      Copy_Back : Boolean := False);

   procedure Update_Layers;

end FB_Interface;
