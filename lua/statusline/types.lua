---@alias StatuslineBlockDisplay fun(config?: StatuslineConfig): string
---@alias StatuslineBlockCondition fun(config?: StatuslineConfig): boolean

---@class StatuslineBlock
---@field display? StatuslineBlockDisplay
---@field cond? StatuslineBlockCondition
