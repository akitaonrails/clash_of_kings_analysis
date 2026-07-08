----------------------------
-- Author: Elex
-- Date: 2025-04-28 Monday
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
local KingBiographySkillIntroView_ui = class("KingBiographySkillIntroView_ui")

--#ui propertys


--#function
function KingBiographySkillIntroView_ui:create(owner, viewType, paramTable)
	local ret = KingBiographySkillIntroView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("KingBiographySkillIntroView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingBiographySkillIntroView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF13, "10010040")
end

function KingBiographySkillIntroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingBiographySkillIntroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingBiographySkillIntroView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function KingBiographySkillIntroView_ui:initTableView()
	TableViewSmoker:createView(self, "m_skillInfoTableView", "game.activity.KingBiography.KingBiographySkillTextCell", 1, 6, "KingBiographySkillTextCell")
	TableViewSmoker:createView(self, "m_skillUpgradeLabel", "game.activity.KingBiography.KingBiographySkillTextCell", 1, 5, "KingBiographySkillTextCell")
end

function KingBiographySkillIntroView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingBiographySkillIntroView_ui

