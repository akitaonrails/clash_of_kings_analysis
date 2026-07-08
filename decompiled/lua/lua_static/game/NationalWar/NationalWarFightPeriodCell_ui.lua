----------------------------
-- Author: Elex
-- Date: 2019-10-10 Thursday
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
local NationalWarFightPeriodCell_ui = class("NationalWarFightPeriodCell_ui")

--#ui propertys


--#function
function NationalWarFightPeriodCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarFightPeriodCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("NationalWarFightPeriodCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarFightPeriodCell_ui:initLang()
end

function NationalWarFightPeriodCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarFightPeriodCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarFightPeriodCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function NationalWarFightPeriodCell_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

return NationalWarFightPeriodCell_ui

