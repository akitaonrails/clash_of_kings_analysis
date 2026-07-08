----------------------------
-- Author: Elex
-- Date: 2025-02-13 Thursday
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
local SkyCityShopClubBuyView_ui = class("SkyCityShopClubBuyView_ui")

--#ui propertys


--#function
function SkyCityShopClubBuyView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopClubBuyView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityShopClubBuyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityShopClubBuyView_ui:initLang()
	LabelSmoker:setText(self.m_skipanimTxt, "52802740")
end

function SkyCityShopClubBuyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopClubBuyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityShopClubBuyView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SkyCityShopClubBuyView_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

function SkyCityShopClubBuyView_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function SkyCityShopClubBuyView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function SkyCityShopClubBuyView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function SkyCityShopClubBuyView_ui:onClickOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen", pSender, event)
end

return SkyCityShopClubBuyView_ui

