----------------------------
-- Author: Elex
-- Date: 2023-08-28 Monday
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
local DressIntroductionCell_ui = class("DressIntroductionCell_ui")

--#ui propertys


--#function
function DressIntroductionCell_ui:create(owner, viewType, paramTable)
	local ret = DressIntroductionCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("DressIntroductionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DressIntroductionCell_ui:initLang()
end

function DressIntroductionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DressIntroductionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DressIntroductionCell_ui:onClickDetailBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtnClick", pSender, event)
end

function DressIntroductionCell_ui:onClickUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtnClick", pSender, event)
end

function DressIntroductionCell_ui:onClickFuseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFuseBtnClick", pSender, event)
end

function DressIntroductionCell_ui:onClickFuMoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFuMoBtnClick", pSender, event)
end

return DressIntroductionCell_ui

