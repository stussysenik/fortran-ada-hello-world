package Scene_Graph is

   type Node_Type is (Root, Rect, Circle, Text);

   type Transform is record
      X, Y     : Float := 0.0;
      Rotation : Float := 0.0;
      Scale_X  : Float := 1.0;
      Scale_Y  : Float := 1.0;
   end record;

   type Base_Node is abstract tagged record
      Id        : Integer;
      Parent_Id : Integer := -1; -- -1 means no parent
      Kind      : Node_Type;
      Trans     : Transform;
      Visible   : Boolean := True;
   end record;

   type Node_Access is access all Base_Node'Class;

   procedure Render (Self : Base_Node) is abstract;
   
   -- Shape Node
   type Shape_Node is new Base_Node with record
      Width, Height : Float := 0.1;
      Color_Val     : Float := 1.0;
   end record;

   overriding procedure Render (Self : Shape_Node);

   -- Circle Node
   type Circle_Node is new Base_Node with record
      Radius    : Float := 0.05;
      Color_Val : Float := 1.0;
   end record;

   overriding procedure Render (Self : Circle_Node);

   -- Global Scene Manager
   procedure Add_Node (Kind : Node_Type; X, Y : Float);
   procedure Update_Node (Id : Integer; X, Y : Float);
   procedure Render_Scene;
   
   -- Snapping
   procedure Snap_Position (Raw_X, Raw_Y : Float; Snapped_X, Snapped_Y : out Float);

end Scene_Graph;
