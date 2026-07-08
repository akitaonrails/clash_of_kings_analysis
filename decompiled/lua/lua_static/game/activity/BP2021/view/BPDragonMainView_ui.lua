----------------------------
-- Author: Elex
-- Date: 2022-07-01 Friday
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
local BPDragonMainView_ui = class("BPDragonMainView_ui")

--#ui propertys


--#function
function BPDragonMainView_ui:create(owner, viewType, paramTable)
	local ret = BPDragonMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BPDragonMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BPDragonMainView_ui:initLang()
	LabelSmoker:setText(self.m_lblTime, "623057")
	LabelSmoker:setText(self.m_lblDes, "623082")
	ButtonSmoker:setText(self.m_btnAllRwd, "164205")
	MarqueeSmoker:setText(self.m_sTitle1, "221100")
	MarqueeSmoker:setText(self.m_sTitle2, "221100")
	MarqueeSmoker:setText(self.m_sTitle3, "221100")
end

function BPDragonMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BPDragonMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BPDragonMainView_ui:topBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "topBlockClick", pSender, event)
end

function BPDragonMainView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function BPDragonMainView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function BPDragonMainView_ui:onClickTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab3", pSender, event)
end

function BPDragonMainView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function BPDragonMainView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function BPDragonMainView_ui:onClickAllReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllReward", pSender, event)
end

return BPDragonMainView_ui

