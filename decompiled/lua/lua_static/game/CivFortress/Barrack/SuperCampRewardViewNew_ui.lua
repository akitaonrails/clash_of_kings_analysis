----------------------------
-- Author: Elex
-- Date: 2020-12-22 Tuesday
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
local SuperCampRewardViewNew_ui = class("SuperCampRewardViewNew_ui")

--#ui propertys


--#function
function SuperCampRewardViewNew_ui:create(owner, viewType, paramTable)
	local ret = SuperCampRewardViewNew_ui.new()
	CustomUtility:LoadUi("SuperCampRewardViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SuperCampRewardViewNew_ui:initLang()
end

function SuperCampRewardViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SuperCampRewardViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SuperCampRewardViewNew_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function SuperCampRewardViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardsTableView", "game.CivFortress.Barrack.SuperCampRewardCell", 1, 4, "SuperCampRewardCell")
end

function SuperCampRewardViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SuperCampRewardViewNew_ui

