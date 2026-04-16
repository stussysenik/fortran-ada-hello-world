with Ada.Containers.Indefinite_Vectors;

package body Scene_Graph is

   -- Import Fortran Rasterization
   procedure Fortran_Draw_Rect (X, Y, W, H, Val : Float) with
     Import, Convention => C, External_Name => "fortran_draw_rect";

   procedure Fortran_Draw_Circle (CX, CY, R, Val : Float) with
     Import, Convention => C, External_Name => "fortran_draw_circle";

   -- Scene Storage
   package Node_Vectors is new Ada.Containers.Indefinite_Vectors 
     (Positive, Base_Node'Class);
   Scene_Nodes : Node_Vectors.Vector;
   Next_Id : Integer := 1;

   overriding procedure Render (Self : Shape_Node) is
   begin
      Fortran_Draw_Rect 
        (Self.Trans.X, Self.Trans.Y, Self.Width, Self.Height, Self.Color_Val);
   end Render;

   overriding procedure Render (Self : Circle_Node) is
   begin
      Fortran_Draw_Circle 
        (Self.Trans.X, Self.Trans.Y, Self.Radius, Self.Color_Val);
   end Render;

   procedure Add_Node (Kind : Node_Type; X, Y : Float) is
   begin
      case Kind is
         when Rect =>
            declare
               Node : Shape_Node;
            begin
               Node.Id := Next_Id;
               Node.Kind := Kind;
               Node.Trans.X := X;
               Node.Trans.Y := Y;
               Node.Width := 0.2;
               Node.Height := 0.1;
               Node.Color_Val := 1.0;
               Scene_Nodes.Append (Base_Node'Class (Node));
            end;
         when Circle =>
            declare
               Node : Circle_Node;
            begin
               Node.Id := Next_Id;
               Node.Kind := Kind;
               Node.Trans.X := X;
               Node.Trans.Y := Y;
               Node.Radius := 0.1;
               Node.Color_Val := 0.8;
               Scene_Nodes.Append (Base_Node'Class (Node));
            end;
         when others => null;
      end case;
      Next_Id := Next_Id + 1;
   end Add_Node;

   procedure Update_Node (Id : Integer; X, Y : Float) is
   begin
      for I in 1 .. Scene_Nodes.Last_Index loop
         if Scene_Nodes.Element (I).Id = Id then
            declare
               Node : Base_Node'Class := Scene_Nodes.Element (I);
            begin
               Node.Trans.X := X;
               Node.Trans.Y := Y;
               Scene_Nodes.Replace_Element (I, Node);
            end;
            exit;
         end if;
      end loop;
   end Update_Node;

   procedure Render_Scene is
   begin
      for I in 1 .. Scene_Nodes.Last_Index loop
         Scene_Nodes.Element (I).Render;
      end loop;
   end Render_Scene;

   procedure Snap_Position (Raw_X, Raw_Y : Float; Snapped_X, Snapped_Y : out Float) is
      Threshold : constant Float := 0.02;
      -- Snap to 0, 0.5, 1 and Golden Ratio
      Targets : array (1 .. 5) of Float := (0.0, 0.5, 1.0, 0.381966, 0.618034);
      
      function Snap (Val : Float) return Float is
         Closest : Float := Val;
         Min_Dist : Float := Threshold;
      begin
         for T of Targets loop
            if abs (Val - T) < Min_Dist then
               Min_Dist := abs (Val - T);
               Closest := T;
            end if;
         end loop;
         return Closest;
      end Snap;
   begin
      Snapped_X := Snap (Raw_X);
      Snapped_Y := Snap (Raw_Y);
   end Snap_Position;

end Scene_Graph;
