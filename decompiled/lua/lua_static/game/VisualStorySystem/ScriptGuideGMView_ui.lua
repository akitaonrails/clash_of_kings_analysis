----------------------------
-- Author: Elex
-- Date: 2023-05-04 Thursday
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
local ScriptGuideGMView_ui = class("ScriptGuideGMView_ui")

--#ui propertys


--#function
function ScriptGuideGMView_ui:create(owner, viewType, paramTable)
	local ret = ScriptGuideGMView_ui.new()
	CustomUtility:LoadUi("ScriptGuideGMView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ScriptGuideGMView_ui:initLang()
end

function ScriptGuideGMView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScriptGuideGMView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScriptGuideGMView_ui:onPlayClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlayClick", pSender, event)
end

function ScriptGuideGMView_ui:onGotoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoClick", pSender, event)
end

function ScriptGuideGMView_ui:onUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpClick", pSender, event)
end

function ScriptGuideGMView_ui:onDownClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDownClick", pSender, event)
end

function ScriptGuideGMView_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function ScriptGuideGMView_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function ScriptGuideGMView_ui:onUIClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUIClick", pSender, event)
end

function ScriptGuideGMView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function ScriptGuideGMView_ui:onDataClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDataClick", pSender, event)
end

function ScriptGuideGMView_ui:initTableView()
	TableViewSmoker:createView(self, "m_debugList", "game.VisualStorySystem.ScriptGuideGMViewCell", 1, 11, "ScriptGuideGMViewCelll")
end

function ScriptGuideGMView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ScriptGuideGMView_ui

