----------------------------
-- Author: Elex
-- Date: 2019-09-11 Wednesday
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
local KingdomWarExpedition_ui = class("KingdomWarExpedition_ui")

--#ui propertys


--#function
function KingdomWarExpedition_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarExpedition_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomWarExpedition.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomWarExpedition_ui:initLang()
end

function KingdomWarExpedition_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarExpedition_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomWarExpedition_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function KingdomWarExpedition_ui:onClickGoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoBtn", pSender, event)
end

return KingdomWarExpedition_ui

