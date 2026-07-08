----------------------------
-- Author: Elex
-- Date: 2019-09-03 Tuesday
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
local AlchemyModelStarView_ui = class("AlchemyModelStarView_ui")

--#ui propertys


--#function
function AlchemyModelStarView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyModelStarView_ui.new()
	CustomUtility:LoadUi("AlchemyModelStarView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyModelStarView_ui:initLang()
	LabelSmoker:setText(self.m_tipsLabel, "9711233")
	LabelSmoker:setText(self.m_title, "9711223")
end

function AlchemyModelStarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyModelStarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyModelStarView_ui:onClickUseTool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseTool", pSender, event)
end

return AlchemyModelStarView_ui

