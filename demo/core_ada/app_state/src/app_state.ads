package App_State is
   -- Gallery states
   type Gallery_Type is (Fluid_Ink, High_Density_Particles, Typography_Vapor);
   
   procedure Assured_Step (DT : Float; Simulation_Stability : out Float);
   pragma Export (C, Assured_Step, "assured_step");

   procedure Next_Gallery;
   pragma Export (C, Next_Gallery, "next_gallery");
   
   procedure Prev_Gallery;
   pragma Export (C, Prev_Gallery, "prev_gallery");

   function Get_Gallery_Index return Integer;
   pragma Export (C, Get_Gallery_Index, "get_gallery_index");

   procedure Resolve_Snap (Raw_X, Raw_Y : Float; Snapped_X, Snapped_Y : out Float);
   pragma Export (C, Resolve_Snap, "resolve_snap");

   procedure Add_Shape (Kind : Integer; X, Y : Float);
   pragma Export (C, Add_Shape, "add_shape");

   procedure Update_Shape (Id : Integer; X, Y : Float);
   pragma Export (C, Update_Shape, "update_shape");

   function Get_UI_Color_R return Float;
   function Get_UI_Color_G return Float;
   function Get_UI_Color_B return Float;
   pragma Export (C, Get_UI_Color_R, "get_ui_color_r");
   pragma Export (C, Get_UI_Color_G, "get_ui_color_g");
   pragma Export (C, Get_UI_Color_B, "get_ui_color_b");

end App_State;
