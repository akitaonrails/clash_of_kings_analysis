----------------------------
-- Author: Elex
-- Date: 2021-05-31 Monday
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
local S4ShopView_ui = class("S4ShopView_ui")

--#ui propertys


--#function
function S4ShopView_ui:create(owner, viewType, paramTable)
	local ret = S4ShopView_ui.new()
	CustomUtility:LoadUi("DragonWorldCupS4ShopView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4ShopView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52133143")
end

function S4ShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4ShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4ShopView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function S4ShopView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

return S4ShopView_ui

