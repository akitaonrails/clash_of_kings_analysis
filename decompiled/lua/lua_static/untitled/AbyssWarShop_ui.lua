----------------------------
-- Author: Elex
-- Date: 2026-01-22 Thursday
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
local AbyssWarShop_ui = class("AbyssWarShop_ui")

--#ui propertys


--#function
function AbyssWarShop_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarShop_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarShop.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarShop_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTime, "133106")
end

function AbyssWarShop_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarShop_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarShop_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function AbyssWarShop_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AbyssWarShop_ui:onGoMainView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoMainView", pSender, event)
end

return AbyssWarShop_ui

