local env_var = {
    files_manager = os.getenv("FILE_MANAGER") or "nautilus",
    browser = os.getenv("BROWSER") or "chrome"
}

return env_var