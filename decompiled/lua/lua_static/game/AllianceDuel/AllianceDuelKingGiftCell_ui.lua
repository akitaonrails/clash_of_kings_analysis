----------------------------
-- Author: Elex
-- Date: 2019-11-18 Monday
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
local AllianceDuelKingGiftCell_ui = class("AllianceDuelKingGiftCell_ui")

--#ui propertys


--#function
function AllianceDuelKingGiftCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelKingGiftCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AllianceDuelKingGiftCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelKingGiftCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnGiveReward, "623927")
end

function AllianceDuelKingGiftCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelKingGiftCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelKingGiftCell_ui:onClickGiveReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGiveReward", pSender, event)
end

return AllianceDuelKingGiftCell_ui

