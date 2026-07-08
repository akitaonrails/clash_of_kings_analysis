----------------------------
-- Author: Elex
-- Date: 2019-02-20 Wednesday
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
local VoidBattlefieldDeclareWarView_ui = class("VoidBattlefieldDeclareWarView_ui")

--#ui propertys


--#function
function VoidBattlefieldDeclareWarView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldDeclareWarView_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldDeclareWarView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldDeclareWarView_ui:initLang()
end

function VoidBattlefieldDeclareWarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldDeclareWarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldDeclareWarView_ui:onBtnAttKing(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAttKing", pSender, event)
end

function VoidBattlefieldDeclareWarView_ui:onBtnDefKing(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDefKing", pSender, event)
end

function VoidBattlefieldDeclareWarView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function VoidBattlefieldDeclareWarView_ui:onClickTroopList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopList", pSender, event)
end

function VoidBattlefieldDeclareWarView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return VoidBattlefieldDeclareWarView_ui

