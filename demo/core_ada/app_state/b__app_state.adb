pragma Warnings (Off);
pragma Ada_95;
pragma Source_File_Name (ada_main, Spec_File_Name => "b__app_state.ads");
pragma Source_File_Name (ada_main, Body_File_Name => "b__app_state.adb");
pragma Suppress (Overflow_Check);
with Ada.Exceptions;

package body ada_main is

   E017 : Short_Integer; pragma Import (Ada, E017, "ada__exceptions_E");
   E013 : Short_Integer; pragma Import (Ada, E013, "system__soft_links_E");
   E011 : Short_Integer; pragma Import (Ada, E011, "system__exception_table_E");
   E026 : Short_Integer; pragma Import (Ada, E026, "ada__numerics_E");
   E020 : Short_Integer; pragma Import (Ada, E020, "system__exceptions_E");
   E054 : Short_Integer; pragma Import (Ada, E054, "system__soft_links__initialize_E");
   E081 : Short_Integer; pragma Import (Ada, E081, "ada__containers_E");
   E087 : Short_Integer; pragma Import (Ada, E087, "ada__io_exceptions_E");
   E008 : Short_Integer; pragma Import (Ada, E008, "ada__strings_E");
   E058 : Short_Integer; pragma Import (Ada, E058, "ada__strings__utf_encoding_E");
   E099 : Short_Integer; pragma Import (Ada, E099, "interfaces__c_E");
   E066 : Short_Integer; pragma Import (Ada, E066, "ada__tags_E");
   E006 : Short_Integer; pragma Import (Ada, E006, "ada__strings__text_buffers_E");
   E086 : Short_Integer; pragma Import (Ada, E086, "ada__streams_E");
   E093 : Short_Integer; pragma Import (Ada, E093, "system__finalization_root_E");
   E084 : Short_Integer; pragma Import (Ada, E084, "ada__finalization_E");
   E111 : Short_Integer; pragma Import (Ada, E111, "system__storage_pools_E");
   E114 : Short_Integer; pragma Import (Ada, E114, "system__storage_pools__subpools_E");
   E106 : Short_Integer; pragma Import (Ada, E106, "system__pool_global_E");
   E080 : Short_Integer; pragma Import (Ada, E080, "scene_graph_E");
   E002 : Short_Integer; pragma Import (Ada, E002, "app_state_E");

   Sec_Default_Sized_Stacks : array (1 .. 1) of aliased System.Secondary_Stack.SS_Stack (System.Parameters.Runtime_Default_Sec_Stack_Size);

   Local_Priority_Specific_Dispatching : constant String := "";
   Local_Interrupt_States : constant String := "";

   Is_Elaborated : Boolean := False;

   procedure finalize_library is
   begin
      declare
         procedure F1;
         pragma Import (Ada, F1, "scene_graph__finalize_body");
      begin
         E080 := E080 - 1;
         if E080 = 0 then
            F1;
         end if;
      end;
      declare
         procedure F2;
         pragma Import (Ada, F2, "scene_graph__finalize_spec");
      begin
         if E080 = 0 then
            F2;
         end if;
      end;
      E106 := E106 - 1;
      declare
         procedure F3;
         pragma Import (Ada, F3, "system__pool_global__finalize_spec");
      begin
         if E106 = 0 then
            F3;
         end if;
      end;
      E114 := E114 - 1;
      declare
         procedure F4;
         pragma Import (Ada, F4, "system__storage_pools__subpools__finalize_spec");
      begin
         if E114 = 0 then
            F4;
         end if;
      end;
      declare
         procedure Reraise_Library_Exception_If_Any;
            pragma Import (Ada, Reraise_Library_Exception_If_Any, "__gnat_reraise_library_exception_if_any");
      begin
         Reraise_Library_Exception_If_Any;
      end;
   end finalize_library;

   procedure adafinal is
      procedure s_stalib_adafinal;
      pragma Import (Ada, s_stalib_adafinal, "system__standard_library__adafinal");

      procedure Runtime_Finalize;
      pragma Import (C, Runtime_Finalize, "__gnat_runtime_finalize");

   begin
      if not Is_Elaborated then
         return;
      end if;
      Is_Elaborated := False;
      Runtime_Finalize;
      s_stalib_adafinal;
   end adafinal;

   type No_Param_Proc is access procedure;
   pragma Favor_Top_Level (No_Param_Proc);

   procedure adainit is
      Main_Priority : Integer;
      pragma Import (C, Main_Priority, "__gl_main_priority");
      Time_Slice_Value : Integer;
      pragma Import (C, Time_Slice_Value, "__gl_time_slice_val");
      WC_Encoding : Character;
      pragma Import (C, WC_Encoding, "__gl_wc_encoding");
      Locking_Policy : Character;
      pragma Import (C, Locking_Policy, "__gl_locking_policy");
      Queuing_Policy : Character;
      pragma Import (C, Queuing_Policy, "__gl_queuing_policy");
      Task_Dispatching_Policy : Character;
      pragma Import (C, Task_Dispatching_Policy, "__gl_task_dispatching_policy");
      Priority_Specific_Dispatching : System.Address;
      pragma Import (C, Priority_Specific_Dispatching, "__gl_priority_specific_dispatching");
      Num_Specific_Dispatching : Integer;
      pragma Import (C, Num_Specific_Dispatching, "__gl_num_specific_dispatching");
      Main_CPU : Integer;
      pragma Import (C, Main_CPU, "__gl_main_cpu");
      Interrupt_States : System.Address;
      pragma Import (C, Interrupt_States, "__gl_interrupt_states");
      Num_Interrupt_States : Integer;
      pragma Import (C, Num_Interrupt_States, "__gl_num_interrupt_states");
      Unreserve_All_Interrupts : Integer;
      pragma Import (C, Unreserve_All_Interrupts, "__gl_unreserve_all_interrupts");
      Detect_Blocking : Integer;
      pragma Import (C, Detect_Blocking, "__gl_detect_blocking");
      Default_Stack_Size : Integer;
      pragma Import (C, Default_Stack_Size, "__gl_default_stack_size");
      Default_Secondary_Stack_Size : System.Parameters.Size_Type;
      pragma Import (C, Default_Secondary_Stack_Size, "__gnat_default_ss_size");
      Bind_Env_Addr : System.Address;
      pragma Import (C, Bind_Env_Addr, "__gl_bind_env_addr");
      Interrupts_Default_To_System : Integer;
      pragma Import (C, Interrupts_Default_To_System, "__gl_interrupts_default_to_system");

      procedure Runtime_Initialize (Install_Handler : Integer);
      pragma Import (C, Runtime_Initialize, "__gnat_runtime_initialize");

      Finalize_Library_Objects : No_Param_Proc;
      pragma Import (C, Finalize_Library_Objects, "__gnat_finalize_library_objects");
      Binder_Sec_Stacks_Count : Natural;
      pragma Import (Ada, Binder_Sec_Stacks_Count, "__gnat_binder_ss_count");
      Default_Sized_SS_Pool : System.Address;
      pragma Import (Ada, Default_Sized_SS_Pool, "__gnat_default_ss_pool");

   begin
      if Is_Elaborated then
         return;
      end if;
      Is_Elaborated := True;
      Main_Priority := -1;
      Time_Slice_Value := -1;
      WC_Encoding := 'b';
      Locking_Policy := ' ';
      Queuing_Policy := ' ';
      Task_Dispatching_Policy := ' ';
      Priority_Specific_Dispatching :=
        Local_Priority_Specific_Dispatching'Address;
      Num_Specific_Dispatching := 0;
      Main_CPU := -1;
      Interrupt_States := Local_Interrupt_States'Address;
      Num_Interrupt_States := 0;
      Unreserve_All_Interrupts := 0;
      Detect_Blocking := 0;
      Default_Stack_Size := -1;

      ada_main'Elab_Body;
      Default_Secondary_Stack_Size := System.Parameters.Runtime_Default_Sec_Stack_Size;
      Binder_Sec_Stacks_Count := 1;
      Default_Sized_SS_Pool := Sec_Default_Sized_Stacks'Address;

      Runtime_Initialize (1);

      Finalize_Library_Objects := finalize_library'access;

      if E017 = 0 then
         Ada.Exceptions'Elab_Spec;
      end if;
      if E013 = 0 then
         System.Soft_Links'Elab_Spec;
      end if;
      if E011 = 0 then
         System.Exception_Table'Elab_Body;
      end if;
      E011 := E011 + 1;
      if E026 = 0 then
         Ada.Numerics'Elab_Spec;
      end if;
      E026 := E026 + 1;
      if E020 = 0 then
         System.Exceptions'Elab_Spec;
      end if;
      E020 := E020 + 1;
      if E054 = 0 then
         System.Soft_Links.Initialize'Elab_Body;
      end if;
      E054 := E054 + 1;
      E013 := E013 + 1;
      E017 := E017 + 1;
      if E081 = 0 then
         Ada.Containers'Elab_Spec;
      end if;
      E081 := E081 + 1;
      if E087 = 0 then
         Ada.Io_Exceptions'Elab_Spec;
      end if;
      E087 := E087 + 1;
      if E008 = 0 then
         Ada.Strings'Elab_Spec;
      end if;
      E008 := E008 + 1;
      if E058 = 0 then
         Ada.Strings.Utf_Encoding'Elab_Spec;
      end if;
      E058 := E058 + 1;
      if E099 = 0 then
         Interfaces.C'Elab_Spec;
      end if;
      E099 := E099 + 1;
      if E066 = 0 then
         Ada.Tags'Elab_Spec;
      end if;
      if E066 = 0 then
         Ada.Tags'Elab_Body;
      end if;
      E066 := E066 + 1;
      if E006 = 0 then
         Ada.Strings.Text_Buffers'Elab_Spec;
      end if;
      E006 := E006 + 1;
      if E086 = 0 then
         Ada.Streams'Elab_Spec;
      end if;
      E086 := E086 + 1;
      if E093 = 0 then
         System.Finalization_Root'Elab_Spec;
      end if;
      E093 := E093 + 1;
      if E084 = 0 then
         Ada.Finalization'Elab_Spec;
      end if;
      E084 := E084 + 1;
      if E111 = 0 then
         System.Storage_Pools'Elab_Spec;
      end if;
      E111 := E111 + 1;
      if E114 = 0 then
         System.Storage_Pools.Subpools'Elab_Spec;
      end if;
      E114 := E114 + 1;
      if E106 = 0 then
         System.Pool_Global'Elab_Spec;
      end if;
      E106 := E106 + 1;
      if E080 = 0 then
         Scene_Graph'Elab_Spec;
      end if;
      if E080 = 0 then
         Scene_Graph'Elab_Body;
      end if;
      E080 := E080 + 1;
      E002 := E002 + 1;
   end adainit;

--  BEGIN Object file/option list
   --   obj/development/scene_graph.o
   --   obj/development/app_state.o
   --   -Lobj/development/
   --   -L/Users/s3nik/.local/share/alire/toolchains/gnat_native_15.1.2_60748c54/lib/gcc/aarch64-apple-darwin23.6.0/15.0.1/adalib/
   --   -static
   --   -lgnat
--  END Object file/option list   

end ada_main;
