#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include <string>
#include <vector>

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Busca la carpeta linux/icons/ relativa al ejecutable o al directorio actual.
static std::string find_icons_dir() {
  std::vector<std::string> candidates;

  g_autoptr(GError) exe_err = nullptr;
  g_autoptr(GFile) exe_file = g_file_new_for_path("/proc/self/exe");
  g_autoptr(GFileInfo) info = g_file_query_info(
      exe_file, G_FILE_ATTRIBUTE_STANDARD_SYMLINK_TARGET,
      G_FILE_QUERY_INFO_NONE, nullptr, &exe_err);
  const char* target =
      info ? g_file_info_get_symlink_target(info) : nullptr;
  if (target != nullptr) {
    g_autofree gchar* exe_dir = g_path_get_dirname(target);
    // Ej. .../build/linux/x64/debug/bundle -> subir 4 niveles a la raíz del proyecto
    g_autofree gchar* p1 = g_build_filename(exe_dir, "icons", nullptr);
    g_autofree gchar* p2 =
        g_build_filename(exe_dir, "..", "..", "..", "..", "linux", "icons",
                         nullptr);
    candidates.emplace_back(p1);
    candidates.emplace_back(p2);
  }

  g_autofree gchar* cwd = g_get_current_dir();
  if (cwd != nullptr) {
    g_autofree gchar* c1 = g_build_filename(cwd, "linux", "icons", nullptr);
    g_autofree gchar* c2 = g_build_filename(cwd, "icons", nullptr);
    candidates.emplace_back(c1);
    candidates.emplace_back(c2);
  }

  for (const auto& dir : candidates) {
    g_autofree gchar* test_file =
        g_build_filename(dir.c_str(), "48x48.png", nullptr);
    if (g_file_test(test_file, G_FILE_TEST_EXISTS)) {
      return dir;
    }
  }

  return "/home/maikel/Documentos/Código Flatter-Dart/biblia_devocional_mg/linux/icons";
}

// Carga los PNG de distintos tamaños desde linux/icons/ en la ventana GTK.
static void apply_window_icons(GtkWindow* window) {
  static const char* kIconFiles[] = {
      "16x16.png",   "24x24.png",   "32x32.png",   "48x48.png",
      "64x64.png",   "128x128.png", "256x256.png", "512x512.png",
  };

  const std::string icons_dir = find_icons_dir();
  GList* pixbufs = nullptr;

  for (const char* file : kIconFiles) {
    g_autofree gchar* full_path =
        g_build_filename(icons_dir.c_str(), file, nullptr);
    if (!g_file_test(full_path, G_FILE_TEST_EXISTS)) {
      continue;
    }

    GError* err = nullptr;
    GdkPixbuf* pixbuf = gdk_pixbuf_new_from_file(full_path, &err);
    if (pixbuf != nullptr) {
      pixbufs = g_list_append(pixbufs, pixbuf);
    } else if (err != nullptr) {
      g_warning("No se pudo cargar el icono %s: %s", full_path, err->message);
      g_clear_error(&err);
    }
  }

  if (pixbufs != nullptr) {
    gtk_window_set_icon_list(window, pixbufs);
    g_list_free_full(pixbufs, g_object_unref);
  }
}

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));
      GdkGeometry geometry;
geometry.min_width = 600;
geometry.min_height = 400;

gtk_window_set_geometry_hints(
    GTK_WINDOW(window),
    nullptr,
    &geometry,
    GDK_HINT_MIN_SIZE
);

  apply_window_icons(window);

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "Biblia devocional MG");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "Biblia devocional MG");
  }

  gtk_window_maximize(GTK_WINDOW(window));

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}