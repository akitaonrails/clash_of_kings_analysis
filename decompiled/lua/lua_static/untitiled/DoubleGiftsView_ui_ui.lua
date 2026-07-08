----------------------------
-- Author: Elex
-- Date: 2023-07-06 Thursday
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
local DoubleGiftsView_ui_ui = class("DoubleGiftsView_ui_ui")

--#ui propertys


--#function
function DoubleGiftsView_ui_ui:create(owner, viewType, paramTable)
	local ret = DoubleGiftsView_ui_ui.new()
	CustomUtility:LoadUi("PVERewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DoubleGiftsView_ui_ui:initLang()
end

function DoubleGiftsView_ui_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DoubleGiftsView_ui_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DoubleGiftsView_ui_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

return DoubleGiftsView_ui_ui

