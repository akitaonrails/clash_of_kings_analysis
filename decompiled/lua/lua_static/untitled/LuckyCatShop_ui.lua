----------------------------
-- Author: Elex
-- Date: 2025-07-03 Thursday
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
local LuckyCatShop_ui = class("LuckyCatShop_ui")

--#ui propertys


--#function
function LuckyCatShop_ui:create(owner, viewType, paramTable)
	local ret = LuckyCatShop_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("LuckyCatShop.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LuckyCatShop_ui:initLang()
end

function LuckyCatShop_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LuckyCatShop_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LuckyCatShop_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function LuckyCatShop_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function LuckyCatShop_ui:onGoMainView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoMainView", pSender, event)
end

return LuckyCatShop_ui

