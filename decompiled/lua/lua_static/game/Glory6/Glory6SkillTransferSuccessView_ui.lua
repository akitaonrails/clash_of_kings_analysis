----------------------------
-- Author: Elex
-- Date: 2018-08-02 Thursday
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
local Glory6SkillTransferSuccessView_ui = class("Glory6SkillTransferSuccessView_ui")

--#ui propertys


--#function
function Glory6SkillTransferSuccessView_ui:create(owner, viewType, paramTable)
	local ret = Glory6SkillTransferSuccessView_ui.new()
	CustomUtility:LoadUi("Glory6SkillTransferSuccessView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6SkillTransferSuccessView_ui:initLang()
end

function Glory6SkillTransferSuccessView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6SkillTransferSuccessView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6SkillTransferSuccessView_ui:onClickSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSure", pSender, event)
end

return Glory6SkillTransferSuccessView_ui

