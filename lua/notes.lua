-- TODO: Autoclose buffer un bufleave

local data_path = vim.fn.stdpath('data')
local handle = vim.uv.new_fs_event()

local NOTES_FNAME = "notes.md"




function Get_notes_full_path()
    return string.format("%s/%s", data_path, NOTES_FNAME)
end

local notes_path = Get_notes_full_path()
local date_title_pattern = "^## %d%d%d%d%-%d%d%-%d%d%s*$"

local function read_notes_lines()
    local ok, lines = pcall(vim.fn.readfile, notes_path)
    if ok then
        return lines
    end
    return {}
end

local function ensure_notes_date_title()
    local first_line = vim.fn.filereadable(notes_path) == 1 and vim.fn.readfile(notes_path, "", 1)[1] or nil
    -- if first_line and first_line:match(date_title_pattern) then
    if first_line and first_line == string.format("## %s", os.date("%Y-%m-%d")) then
        return
    end

    local lines = read_notes_lines()
    table.insert(lines, 1, string.format("## %s", os.date("%Y-%m-%d")))
    table.insert(lines, 2, "-------------")
    vim.fn.mkdir(vim.fn.fnamemodify(notes_path, ":h"), "p")
    vim.fn.writefile(lines, notes_path, "s")
end

local function get_notes_buf()
    local buffers = vim.api.nvim_list_bufs()
    for key, buf in pairs(buffers) do
        local buf_name = vim.api.nvim_buf_get_name(buf)
        if buf_name == notes_path then
            return buf
        end
    end
    return vim.api.nvim_create_buf(false, false)
end

function load_notes()
    ensure_notes_date_title()
    local notes_buf = get_notes_buf()
    vim.api.nvim_buf_set_name(notes_buf, notes_path)
    -- vim.api.nvim_buf_set_option(notes_buf, 'filetype', 'markdown')
    vim.api.nvim_set_option_value('filetype', 'markdown', { buf = notes_buf })
    vim.api.nvim_set_option_value('swapfile', false, { buf = notes_buf })
    vim.api.nvim_set_option_value('autowriteall', true, {})
    vim.api.nvim_buf_call(notes_buf, vim.cmd.edit)
    vim.api.nvim_win_set_buf(0, notes_buf)
end

local function setup()
    vim.api.nvim_create_user_command('Notes', load_notes, {})
end

return { setup = setup }
