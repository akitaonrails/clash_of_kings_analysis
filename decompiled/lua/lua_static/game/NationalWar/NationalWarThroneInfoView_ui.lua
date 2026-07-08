----------------------------
-- Author: Elex
-- Date: 2019-07-19 Friday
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
local NationalWarThroneInfoView_ui = class("NationalWarThroneInfoView_ui")

--#ui propertys


--#function
function NationalWarThroneInfoView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarThroneInfoView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NationalWarThroneInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarThroneInfoView_ui:initLang()
end

function NationalWarThroneInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarThroneInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarThroneInfoView_ui:onHistoryClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHistoryClick", pSender, event)
end

function NationalWarThroneInfoView_ui:onKingRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKingRecordClick", pSender, event)
end

function NationalWarThroneInfoView_ui:onSelectTimeBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectTimeBtnClick", pSender, event)
end

function NationalWarThroneInfoView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

return NationalWarThroneInfoView_ui

