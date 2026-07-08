----------------------------
-- Author: Elex
-- Date: 2019-07-08 Monday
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
local BattlePassAvatarPreView_ui = class("BattlePassAvatarPreView_ui")

--#ui propertys


--#function
function BattlePassAvatarPreView_ui:create(owner, viewType, paramTable)
	local ret = BattlePassAvatarPreView_ui.new()
	CustomUtility:DoRes(506, true)
	CustomUtility:LoadUi("BattlePassAvatarPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassAvatarPreView_ui:initLang()
end

function BattlePassAvatarPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassAvatarPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassAvatarPreView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return BattlePassAvatarPreView_ui

