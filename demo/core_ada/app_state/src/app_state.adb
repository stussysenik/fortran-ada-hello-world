with Scene_Graph;

package body App_State is

   Current_Gallery : Gallery_Type := Fluid_Ink;

   procedure Fortran_Fluid_Step (DT : Float);
   pragma Import (C, Fortran_Fluid_Step, "fluid_step");

   procedure Assured_Step (DT : Float; Simulation_Stability : out Float) is
      Fixed_DT : constant Float := 1.0 / 60.0;
   begin
      Fortran_Fluid_Step (Fixed_DT);
      Scene_Graph.Render_Scene;
      Simulation_Stability := 1.0; 
   end Assured_Step;

   procedure Resolve_Snap (Raw_X, Raw_Y : Float; Snapped_X, Snapped_Y : out Float) is
   begin
      Scene_Graph.Snap_Position (Raw_X, Raw_Y, Snapped_X, Snapped_Y);
   end Resolve_Snap;

   procedure Add_Shape (Kind : Integer; X, Y : Float) is
      use Scene_Graph;
   begin
      case Kind is
         when 1 => Add_Node (Rect, X, Y);
         when 2 => Add_Node (Circle, X, Y);
         when others => null;
      end case;
   end Add_Shape;

   procedure Update_Shape (Id : Integer; X, Y : Float) is
   begin
      Scene_Graph.Update_Node (Id, X, Y);
   end Update_Shape;

   procedure Next_Gallery is
   begin
      if Current_Gallery = Gallery_Type'Last then
         Current_Gallery := Gallery_Type'First;
      else
         Current_Gallery := Gallery_Type'Succ(Current_Gallery);
      end if;
   end Next_Gallery;

   procedure Prev_Gallery is
   begin
      if Current_Gallery = Gallery_Type'First then
         Current_Gallery := Gallery_Type'Last;
      else
         Current_Gallery := Gallery_Type'Pred(Current_Gallery);
      end if;
   end Prev_Gallery;

   function Get_Gallery_Index return Integer is
   begin
      return Gallery_Type'Pos(Current_Gallery);
   end Get_Gallery_Index;

   function Get_UI_Color_R return Float is
   begin
      case Current_Gallery is
         when Fluid_Ink => return 0.96;
         when High_Density_Particles => return 0.10;
         when Typography_Vapor => return 0.98;
      end case;
   end Get_UI_Color_R;

   function Get_UI_Color_G return Float is
   begin
      case Current_Gallery is
         when Fluid_Ink => return 0.97;
         when High_Density_Particles => return 0.12;
         when Typography_Vapor => return 0.92;
      end case;
   end Get_UI_Color_G;

   function Get_UI_Color_B return Float is
   begin
      case Current_Gallery is
         when Fluid_Ink => return 0.98;
         when High_Density_Particles => return 0.15;
         when Typography_Vapor => return 0.90;
      end case;
   end Get_UI_Color_B;

end App_State;
