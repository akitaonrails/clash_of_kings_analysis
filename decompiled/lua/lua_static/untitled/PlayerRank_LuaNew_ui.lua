----------------------------
-- Author: Elex
-- Date: 2025-09-01 Monday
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
local PlayerRank_LuaNew_ui = class("PlayerRank_LuaNew_ui")

--#ui propertys


--#function
function PlayerRank_LuaNew_ui:create(owner, viewType, paramTable)
	local ret = PlayerRank_LuaNew_ui.new()
	CustomUtility:LoadUi("PlayerRank_LuaNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlayerRank_LuaNew_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52631201")
end

function PlayerRank_LuaNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlayerRank_LuaNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PlayerRank_LuaNew_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function PlayerRank_LuaNew_ui:onClickRankBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn2", pSender, event)
end

function PlayerRank_LuaNew_ui:onClickRankBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn1", pSender, event)
end

function PlayerRank_LuaNew_ui:onclickHide(pSender, event)
	ButtonSmoker:forwardFunction(self, "onclickHide", pSender, event)
end

function PlayerRank_LuaNew_ui:onClickArrowLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArrowLeft", pSender, event)
end

function PlayerRank_LuaNew_ui:onClickArrowRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArrowRight", pSender, event)
end

function PlayerRank_LuaNew_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

return PlayerRank_LuaNew_ui

