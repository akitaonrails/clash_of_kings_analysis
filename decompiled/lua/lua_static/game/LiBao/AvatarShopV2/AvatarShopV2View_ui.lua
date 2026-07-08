----------------------------
-- Author: Elex
-- Date: 2025-02-26 Wednesday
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
local AvatarShopV2View_ui = class("AvatarShopV2View_ui")

--#ui propertys


--#function
function AvatarShopV2View_ui:create(owner, viewType, paramTable)
	local ret = AvatarShopV2View_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AvatarShopV2View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AvatarShopV2View_ui:initLang()
	LabelSmoker:setText(self.m_labelFetters, "350201")
	LabelSmoker:setText(self.m_pLabelTTF15, "350170")
	LabelSmoker:setText(self.m_pLabelTTF15, "132206")
	ButtonSmoker:setText(self.m_btnDress, "350168")
	ButtonSmoker:setText(self.m_btnShop, "350169")
end

function AvatarShopV2View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AvatarShopV2View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AvatarShopV2View_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function AvatarShopV2View_ui:onClickBtnIndex(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnIndex", pSender, event)
end

function AvatarShopV2View_ui:onBtnCityClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCityClick", pSender, event)
end

function AvatarShopV2View_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function AvatarShopV2View_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function AvatarShopV2View_ui:onClickBtnUseAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUseAll", pSender, event)
end

function AvatarShopV2View_ui:onClickGotoScale(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoScale", pSender, event)
end

function AvatarShopV2View_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function AvatarShopV2View_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

return AvatarShopV2View_ui

