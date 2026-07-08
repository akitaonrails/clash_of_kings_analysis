----------------------------
-- Author: Elex
-- Date: 2017-07-25 Tuesday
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
local NewbeeCastleRewardCell_ui = class("NewbeeCastleRewardCell_ui")

--#ui propertys


--#function
function NewbeeCastleRewardCell_ui:create(owner, viewType)
	local ret = NewbeeCastleRewardCell_ui.new()
	CustomUtility:LoadUi("NewbeeCastleRewardCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewbeeCastleRewardCell_ui:initLang()
end

function NewbeeCastleRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewbeeCastleRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewbeeCastleRewardCell_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return NewbeeCastleRewardCell_ui

