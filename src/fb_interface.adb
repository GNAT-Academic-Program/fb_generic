with FB_Control;
with FB_Data;

package body FB_Interface is

   --  Instantiate control plane
   package Ctrl is new FB_Control
     (LCD_Width           => LCD_Width,
      LCD_Height          => LCD_Height,
      Swapped             => Swapped,
      DC_Initialize       => DC_Initialize,
      DC_Is_Initialized   => DC_Is_Initialized,
      DC_Set_Background   => DC_Set_Background,
      DC_Reload           => DC_Reload,
      DC_Reload_Async     => DC_Reload_Async,
      DC_Wait_For_Reload  => DC_Wait_For_Reload,
      DC_Set_Frame_Buffer => DC_Set_Frame_Buffer);

   --  Instantiate data plane
   package Data is new FB_Data
     (LCD_Width           => LCD_Width,
      LCD_Height          => LCD_Height,
      Swapped             => Swapped,
      DC_Layer_Init       => DC_Layer_Init,
      DC_Get_Frame_Buffer => DC_Get_Frame_Buffer,
      Driver_Reserve      => Driver_Reserve,
      Driver_Fill         => Driver_Fill,
      Get_Layers          => Ctrl.Get_Layers,
      Set_Layer           => Ctrl.Set_Layer);

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize (Mode : Wait_Mode := Interrupt) is
   begin
      Ctrl.Initialize (Mode);
   end Initialize;

   ----------------------
   -- Initialize_Layer --
   ----------------------

   procedure Initialize_Layer
     (Layer  : LCD_Layer;
      Format : Pixel_Format;
      X      : Natural  := 0;
      Y      : Natural  := 0;
      Width  : Positive := LCD_Width;
      Height : Positive := LCD_Height)
   is
   begin
      Data.Initialize_Layer (Layer, Format, X, Y, Width, Height);
   end Initialize_Layer;

   -----------------
   -- Initialized --
   -----------------

   function Initialized (Layer : LCD_Layer) return Boolean is
   begin
      return Data.Initialized (Layer);
   end Initialized;

   -----------------------
   -- Get_Hidden_Buffer --
   -----------------------

   function Get_Hidden_Buffer (Layer : LCD_Layer) return Bitmap_Buffer is
   begin
      return Data.Get_Hidden_Buffer (Layer);
   end Get_Hidden_Buffer;

   --------------------
   -- Get_Color_Mode --
   --------------------

   function Get_Color_Mode (Layer : LCD_Layer) return Bitmap_Color_Mode is
   begin
      return Data.Get_Color_Mode (Layer);
   end Get_Color_Mode;

   --------------------
   -- Get_Pixel_Size --
   --------------------

   function Get_Pixel_Size (Layer : LCD_Layer) return Positive is
   begin
      return Data.Get_Pixel_Size (Layer);
   end Get_Pixel_Size;

   --------------------
   -- Set_Background --
   --------------------

   procedure Set_Background (R, G, B : UInt8) is
   begin
      Ctrl.Set_Background (R, G, B);
   end Set_Background;

   ---------------
   -- Get_Width --
   ---------------

   function Get_Width return Positive is
   begin
      return Ctrl.Get_Width;
   end Get_Width;

   ----------------
   -- Get_Height --
   ----------------

   function Get_Height return Positive is
   begin
      return Ctrl.Get_Height;
   end Get_Height;

   ----------------
   -- Is_Swapped --
   ----------------

   function Is_Swapped return Boolean is
   begin
      return Ctrl.Is_Swapped;
   end Is_Swapped;

   ------------------
   -- Update_Layer --
   ------------------

   procedure Update_Layer
     (Layer     : LCD_Layer;
      Copy_Back : Boolean := False)
   is
   begin
      Ctrl.Update_Layer (Layer, Copy_Back);
   end Update_Layer;

   -------------------
   -- Update_Layers --
   -------------------

   procedure Update_Layers is
   begin
      Ctrl.Update_Layers;
   end Update_Layers;

end FB_Interface;
