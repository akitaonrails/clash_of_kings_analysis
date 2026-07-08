----------------------------
-- Author: Elex
-- Date: 2021-06-23 Wednesday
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
local EastRoadDonateCell_ui = class("EastRoadDonateCell_ui")

--#ui propertys


--#function
function EastRoadDonateCell_ui:create(owner, viewType, paramTable)
	local ret = EastRoadDonateCell_ui.new()
	CustomUtility:LoadUi("EastRoadDonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EastRoadDonateCell_ui:initLang()
	ButtonSmoker:setText(self.m_useBtn, "102137")
	ButtonSmoker:setText(self.m_moreBtn, "102162")
end

function EastRoadDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EastRoadDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EastRoadDonateCell_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function EastRoadDonateCell_ui:onClickMoreBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreBtn", pSender, event)
end

function EastRoadDonateCell_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

return EastRoadDonateCell_ui

