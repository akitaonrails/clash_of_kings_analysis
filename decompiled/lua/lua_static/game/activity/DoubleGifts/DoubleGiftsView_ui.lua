----------------------------
-- Author: Elex
-- Date: 2019-07-09 Tuesday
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
local DoubleGiftsView_ui = class("DoubleGiftsView_ui")

--#ui propertys


--#function
function DoubleGiftsView_ui:create(owner, viewType, paramTable)
	local ret = DoubleGiftsView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DoubleGiftsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DoubleGiftsView_ui:initLang()
end

function DoubleGiftsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DoubleGiftsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DoubleGiftsView_ui:onBottomBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBottomBtn3", pSender, event)
end

function DoubleGiftsView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

return DoubleGiftsView_ui

