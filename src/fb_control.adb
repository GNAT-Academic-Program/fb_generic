package body FB_Control is

   --  Local state — legitimate for buffer management
   Layers  : Layer_State_Array;
   DC_Mode : Wait_Mode := Interrupt;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize (Mode : Wait_Mode := Interrupt) is
   begin
      DC_Mode := Mode;
      if not DC_Is_Initialized then
         DC_Initialize;
      end if;
   end Initialize;

   --------------------
   -- Set_Background --
   --------------------

   procedure Set_Background (R, G, B : UInt8) is
   begin
      DC_Set_Background (R, G, B);
   end Set_Background;

   ------------------
   -- Update_Layer --
   ------------------

   procedure Update_Layer
     (Layer     : LCD_Layer;
      Copy_Back : Boolean := False)
   is
      pragma Unreferenced (Copy_Back);
      S : Layer_State renames Layers (Layer);
   begin
      --  Set the new visible buffer (the current hidden buffer)
      DC_Set_Frame_Buffer
        (Layer,
         (if S.Hidden = 0 then S.Buffer_0 else S.Buffer_1));

      --  Flip the hidden index
      S.Hidden := 1 - S.Hidden;

      --  Reload the display controller
      if DC_Mode = Interrupt then
         DC_Reload_Async;
         DC_Wait_For_Reload;
      else
         DC_Reload (Immediate);
      end if;
   end Update_Layer;

   -------------------
   -- Update_Layers --
   -------------------

   procedure Update_Layers is
   begin
      --  Flip all initialized layers
      for Layer in LCD_Layer loop
         if Layers (Layer).Is_Initialized then
            declare
               S : Layer_State renames Layers (Layer);
            begin
               DC_Set_Frame_Buffer
                 (Layer,
                  (if S.Hidden = 0 then S.Buffer_0 else S.Buffer_1));
               S.Hidden := 1 - S.Hidden;
            end;
         end if;
      end loop;

      --  Single reload for all layers
      if DC_Mode = Interrupt then
         DC_Reload_Async;
         DC_Wait_For_Reload;
      else
         DC_Reload (Immediate);
      end if;
   end Update_Layers;

   ----------------
   -- Get_Layers --
   ----------------

   function Get_Layers return Layer_State_Array is
   begin
      return Layers;
   end Get_Layers;

   ---------------
   -- Set_Layer --
   ---------------

   procedure Set_Layer (Layer : LCD_Layer; State : Layer_State) is
   begin
      Layers (Layer) := State;
   end Set_Layer;

   ---------------
   -- Get_Width --
   ---------------

   function Get_Width return Positive is
   begin
      return LCD_Width;
   end Get_Width;

   ----------------
   -- Get_Height --
   ----------------

   function Get_Height return Positive is
   begin
      return LCD_Height;
   end Get_Height;

   ----------------
   -- Is_Swapped --
   ----------------

   function Is_Swapped return Boolean is
   begin
      return Swapped;
   end Is_Swapped;

end FB_Control;
