----------------------------
-- Author: Elex
-- Date: 2022-04-12 Tuesday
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
local MailWorldCupBossCell_ui = class("MailWorldCupBossCell_ui")

--#ui propertys


--#function
function MailWorldCupBossCell_ui:create(owner, viewType, paramTable)
	local ret = MailWorldCupBossCell_ui.new()
	CustomUtility:LoadUi("MailWorldCupBossCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailWorldCupBossCell_ui:initLang()
end

function MailWorldCupBossCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailWorldCupBossCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailWorldCupBossCell_ui

