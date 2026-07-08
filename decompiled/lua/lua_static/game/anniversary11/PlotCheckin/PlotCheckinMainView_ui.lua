----------------------------
-- Author: Elex
-- Date: 2025-06-17 Tuesday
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
local PlotCheckinMainView_ui = class("PlotCheckinMainView_ui")

--#ui propertys


--#function
function PlotCheckinMainView_ui:create(owner, viewType, paramTable)
	local ret = PlotCheckinMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PlotCheckinMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlotCheckinMainView_ui:initLang()
	ButtonSmoker:setText(self.m_btnRewards, "101313")
end

function PlotCheckinMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlotCheckinMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PlotCheckinMainView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function PlotCheckinMainView_ui:onClickBtnPageUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPageUp", pSender, event)
end

function PlotCheckinMainView_ui:onBtnGetRewards(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetRewards", pSender, event)
end

function PlotCheckinMainView_ui:onClickBtnPageUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPageUp", pSender, event)
end

return PlotCheckinMainView_ui

