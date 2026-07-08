----------------------------
-- Author: Elex
-- Date: 2023-10-25 Wednesday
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
local DigTreasureRewardView_ui = class("DigTreasureRewardView_ui")

--#ui propertys


--#function
function DigTreasureRewardView_ui:create(owner, viewType, paramTable)
	local ret = DigTreasureRewardView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("DigTreasureRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DigTreasureRewardView_ui:initLang()
end

function DigTreasureRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DigTreasureRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DigTreasureRewardView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return DigTreasureRewardView_ui

