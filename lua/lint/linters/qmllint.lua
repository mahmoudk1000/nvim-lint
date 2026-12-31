local severities = {
  warning = vim.diagnostic.severity.WARN,
  error = vim.diagnostic.severity.ERROR,
}

return {
  cmd = 'qmllint',
  stdin = false,
  append_fname = true,
  args = { '--json', '-' },
  ignore_exitcode = true,
  parser = function(output)
    local diagnostics = {}
    local ok, decoded = pcall(vim.json.decode, output)
    if not ok or not decoded or not decoded.files then
      return diagnostics
    end

    for _, file in ipairs(decoded.files) do
      for _, warning in ipairs(file.warnings or {}) do
        table.insert(diagnostics, {
          lnum = (warning.line or 1) - 1,
          col = (warning.column or 1) - 1,
          end_lnum = (warning.line or 1) - 1,
          end_col = (warning.column or 1) - 1 + (warning.length or 0),
          severity = severities[warning.type] or vim.diagnostic.severity.WARN,
          message = warning.message,
          source = 'qmllint',
          code = warning.id,
        })
      end
    end

    return diagnostics
  end,
}
