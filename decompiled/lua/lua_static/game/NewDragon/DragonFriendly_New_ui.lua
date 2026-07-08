----------------------------
-- Author: Elex
-- Date: 2019-01-02 Wednesday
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
local DragonFriendly_New_ui = class("DragonFriendly_New_ui")

--#ui propertys


--#function
function DragonFriendly_New_ui:create(owner, viewType, paramTable)
	local ret = DragonFriendly_New_ui.new()
	CustomUtility:DoRes(105, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("DragonFriendly_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonFriendly_New_ui:initLang()
	LabelSmoker:setText(self.m_exploreLabel, "164329")
	LabelSmoker:setText(self.m_intimacyTxt, "164325")
end

function DragonFriendly_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFriendly_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonFriendly_New_ui:onClickExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplore", pSender, event)
end

function DragonFriendly_New_ui:onClickGift(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGift", pSender, event)
end

function DragonFriendly_New_ui:onClickChat(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChat", pSender, event)
end

function DragonFriendly_New_ui:onClickFondle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFondle", pSender, event)
end

function DragonFriendly_New_ui:onClickGreet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGreet", pSender, event)
end

function DragonFriendly_New_ui:onClickHandshake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHandshake", pSender, event)
end

function DragonFriendly_New_ui:onClickSkillBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkillBtn", pSender, event)
end

return DragonFriendly_New_ui

