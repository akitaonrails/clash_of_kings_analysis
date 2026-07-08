----------------------------
-- Author: Elex
-- Date: 2019-12-09 Monday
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
local TiandaoBoxUpgradeView_ui = class("TiandaoBoxUpgradeView_ui")

--#ui propertys


--#function
function TiandaoBoxUpgradeView_ui:create(owner, viewType, paramTable)
	local ret = TiandaoBoxUpgradeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TiandaoBoxUpgradeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TiandaoBoxUpgradeView_ui:initLang()
end

function TiandaoBoxUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TiandaoBoxUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TiandaoBoxUpgradeView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TiandaoBoxUpgradeView_ui:onUpgradeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpgradeButtonClick", pSender, event)
end

function TiandaoBoxUpgradeView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

return TiandaoBoxUpgradeView_ui

