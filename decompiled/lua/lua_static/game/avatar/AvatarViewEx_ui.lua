----------------------------
-- Author: Elex
-- Date: 2025-02-17 Monday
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
local AvatarViewEx_ui = class("AvatarViewEx_ui")

--#ui propertys


--#function
function AvatarViewEx_ui:create(owner, viewType, paramTable)
	local ret = AvatarViewEx_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AvatarViewNewEx.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AvatarViewEx_ui:initLang()
	LabelSmoker:setText(self.m_labelFetters, "350201")
	LabelSmoker:setText(self.m_pLabelTTF15, "350170")
	LabelSmoker:setText(self.m_pLabelTTF15, "132206")
	LabelSmoker:setText(self.m_pLabelTTF15, "9200684")
	ButtonSmoker:setText(self.m_btnDress, "350168")
	ButtonSmoker:setText(self.m_btnShop, "350169")
end

function AvatarViewEx_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AvatarViewEx_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AvatarViewEx_ui:onClickBtnIndex(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnIndex", pSender, event)
end

function AvatarViewEx_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function AvatarViewEx_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function AvatarViewEx_ui:onClickBtnUseAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUseAll", pSender, event)
end

function AvatarViewEx_ui:onClickGotoScale(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoScale", pSender, event)
end

function AvatarViewEx_ui:onClickGotoFumo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoFumo", pSender, event)
end

function AvatarViewEx_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function AvatarViewEx_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

return AvatarViewEx_ui

