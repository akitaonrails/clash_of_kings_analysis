----------------------------
-- Author: Elex
-- Date: 2017-10-18 11:18:06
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
local KingOfAllServerAwardCell_ui = class("KingOfAllServerAwardCell_ui")

--#ui propertys


--#function
function KingOfAllServerAwardCell_ui:create(owner, viewType)
	local ret = KingOfAllServerAwardCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("KingOfAllServerAwardCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingOfAllServerAwardCell_ui:initLang()
end

function KingOfAllServerAwardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingOfAllServerAwardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingOfAllServerAwardCell_ui:onNameButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButtonClick", pSender, event)
end

return KingOfAllServerAwardCell_ui

