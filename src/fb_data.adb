package body FB_Data is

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
      Layers : constant Layer_State_Array := Get_Layers;
      S      : Layer_State := Layers (Layer);
      BPP    : constant Positive := UInt8s_Per_Pixel (To_Color_Mode (Format));
      Sz     : constant UInt32   := UInt32 (Width * Height * BPP);
   begin
      S.Format := Format;
      S.X      := X;
      S.Y      := Y;
      S.W      := Width;
      S.H      := Height;
      --  Buffer_0 is installed as the initial visible buffer below, so the
      --  hidden/draw buffer must be Buffer_1.
      S.Hidden := 1;

      --  Allocate two SDRAM buffers for double-buffering
      S.Buffer_0 := Driver_Reserve (Sz);
      S.Buffer_1 := Driver_Reserve (Sz);

      --  Clear both buffers before LTDC reads them.
      --  SDRAM is uninitialized — without this, noise appears on screen.
      Driver_Fill (S.Buffer_0, Sz);
      Driver_Fill (S.Buffer_1, Sz);

      --  Initialize the DC layer with Buffer_0 as the initial visible buffer
      DC_Layer_Init
        (Layer          => Layer,
         Format         => Format,
         Buffer         => S.Buffer_0,
         X              => X,
         Y              => Y,
         W              => Width,
         H              => Height,
         Constant_Alpha => 255,
         BF             => BF_Pixel_Alpha_X_Constant_Alpha);

      S.Is_Initialized := True;
      Set_Layer (Layer, S);
   end Initialize_Layer;

   -----------------
   -- Initialized --
   -----------------

   function Initialized (Layer : LCD_Layer) return Boolean is
      Layers : constant Layer_State_Array := Get_Layers;
   begin
      return Layers (Layer).Is_Initialized;
   end Initialized;

   -----------------------
   -- Get_Hidden_Buffer --
   -----------------------

   function Get_Hidden_Buffer (Layer : LCD_Layer) return Bitmap_Buffer is
      Layers : constant Layer_State_Array := Get_Layers;
      S      : Layer_State renames Layers (Layer);
   begin
      return Bitmap_Buffer'
        (Addr       => (if S.Hidden = 0 then S.Buffer_0 else S.Buffer_1),
         Width      => S.W,
         Height     => S.H,
         Color_Mode => To_Color_Mode (S.Format),
         Swapped    => Swapped);
   end Get_Hidden_Buffer;

   --------------------
   -- Get_Color_Mode --
   --------------------

   function Get_Color_Mode (Layer : LCD_Layer) return Bitmap_Color_Mode is
      Layers : constant Layer_State_Array := Get_Layers;
   begin
      return To_Color_Mode (Layers (Layer).Format);
   end Get_Color_Mode;

   --------------------
   -- Get_Pixel_Size --
   --------------------

   function Get_Pixel_Size (Layer : LCD_Layer) return Positive is
      Layers : constant Layer_State_Array := Get_Layers;
   begin
      return UInt8s_Per_Pixel (To_Color_Mode (Layers (Layer).Format));
   end Get_Pixel_Size;

end FB_Data;
