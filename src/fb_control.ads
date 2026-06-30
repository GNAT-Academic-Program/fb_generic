with MT;       use MT;
with System;
with DC_Types; use DC_Types;
with FB_Types; use FB_Types;

generic
   LCD_Width  : Positive;
   LCD_Height : Positive;
   Swapped    : Boolean := False;

   with procedure DC_Initialize;
   with function  DC_Is_Initialized return Boolean;
   with procedure DC_Set_Background (R, G, B : UInt8);
   with procedure DC_Reload (Mode : Reload_Mode);
   with procedure DC_Reload_Async;
   with procedure DC_Wait_For_Reload;
   with procedure DC_Set_Frame_Buffer
     (Layer : LCD_Layer;
      Addr  : System.Address);

package FB_Control is

   procedure Initialize (Mode : Wait_Mode := Interrupt);
   --  Initialize the display controller. Idempotent via DC_Is_Initialized.

   procedure Set_Background (R, G, B : UInt8);

   procedure Update_Layer
     (Layer     : LCD_Layer;
      Copy_Back : Boolean := False);
   --  Flip hidden/visible buffers for one layer and reload DC.

   procedure Update_Layers;
   --  Flip all initialized layers atomically, single DC reload.

   --  State accessors for fb_data
   function Get_Layers return Layer_State_Array;
   procedure Set_Layer (Layer : LCD_Layer; State : Layer_State);

   function Get_Width  return Positive;
   function Get_Height return Positive;
   function Is_Swapped return Boolean;

end FB_Control;
