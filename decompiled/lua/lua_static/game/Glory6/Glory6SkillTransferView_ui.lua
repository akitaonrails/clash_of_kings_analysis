----------------------------
-- Author: Elex
-- Date: 2018-07-30 Monday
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
local Glory6SkillTransferView_ui = class("Glory6SkillTransferView_ui")

--#ui propertys


--#function
function Glory6SkillTransferView_ui:create(owner, viewType, paramTable)
	local ret = Glory6SkillTransferView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("Glory6SkillTransferView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6SkillTransferView_ui:initLang()
end

function Glory6SkillTransferView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6SkillTransferView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6SkillTransferView_ui:onClickSrenth(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSrenth", pSender, event)
end

function Glory6SkillTransferView_ui:onClickAddResource(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddResource", pSender, event)
end

return Glory6SkillTransferView_ui

