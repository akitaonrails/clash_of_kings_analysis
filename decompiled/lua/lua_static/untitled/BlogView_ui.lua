----------------------------
-- Author: Elex
-- Date: 2020-10-14 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local BlogView_ui = class("BlogView_ui")

--#ui propertys


--#function
function BlogView_ui:create(owner, viewType, paramTable)
	local ret = BlogView_ui.new()
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("BlogView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlogView_ui:initLang()
end

function BlogView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlogView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlogView_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function BlogView_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function BlogView_ui:onClickShowUpdate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowUpdate", pSender, event)
end

return BlogView_ui

