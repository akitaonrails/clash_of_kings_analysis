----------------------------
-- Author: Elex
-- Date: 2020-02-03 Monday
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
local ChristmasWishesView_ui = class("ChristmasWishesView_ui")

--#ui propertys


--#function
function ChristmasWishesView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasWishesView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChristmasWishesView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasWishesView_ui:initLang()
end

function ChristmasWishesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasWishesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasWishesView_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function ChristmasWishesView_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function ChristmasWishesView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

return ChristmasWishesView_ui

