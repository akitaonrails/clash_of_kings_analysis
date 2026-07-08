----------------------------
-- Author: Elex
-- Date: 2021-04-25 Sunday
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
local WorldCraftRankView_ui = class("WorldCraftRankView_ui")

--#ui propertys


--#function
function WorldCraftRankView_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftRankView_ui.new()
	CustomUtility:LoadUi("WorldCraftRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftRankView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "690099")
	LabelSmoker:setText(self.m_labelTips, "173342")
end

function WorldCraftRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftRankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function WorldCraftRankView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function WorldCraftRankView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

return WorldCraftRankView_ui

