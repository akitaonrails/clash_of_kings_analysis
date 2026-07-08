----------------------------
-- Author: Elex
-- Date: 2022-05-23 Monday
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
local WishTreeRewardView_ui = class("WishTreeRewardView_ui")

--#ui propertys


--#function
function WishTreeRewardView_ui:create(owner, viewType, paramTable)
	local ret = WishTreeRewardView_ui.new()
	CustomUtility:LoadUi("WishTreeRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WishTreeRewardView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "380205")
end

function WishTreeRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WishTreeRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WishTreeRewardView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return WishTreeRewardView_ui

