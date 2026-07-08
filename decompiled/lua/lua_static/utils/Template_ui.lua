-- @Author: tangwen
-- @Desc:   ui 基类
-- @Note:   None

local Drequire = Drequire

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

local Template_ui = class("Template_ui")
utils.Template_ui = Template_ui

function Template_ui:ctor(owner, ccbiUrl, viewType, paramTable, isAutoHd, forward_funcs)
	if isAutoHd == nil then
		isAutoHd = true
	end

	if not table.isNilOrEmpty( forward_funcs ) then
		for _,func_name in ipairs(forward_funcs) do
			if owner[func_name] then
				self[func_name] = function ( t_ui,... )
					local pSender, event = ...
					owner[func_name](owner,pSender, event)
				end
			end
		end
	end

	CustomUtility:LoadUi(ccbiUrl, self, owner, isAutoHd, viewType, paramTable)
	NodeSmoker:registerNodeEvent(self)
end

function Template_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Template_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Template_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function Template_ui:addForwardFuncs(forward_funcs)
	if not table.isNilOrEmpty( forward_funcs ) then
		for _,func_name in ipairs(forward_funcs) do
			if self.owner[func_name] then
				self[func_name] = function ( t_ui,... )
					local pSender, event = ...
					self.owner[func_name](self.owner,pSender, event)
				end
			end
		end
	end
end

function Template_ui:setTableViewDataSource(tvName, data)
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:refreshTableView(self, tvName, data)
end


return Template_ui

