----------------------------
-- Author: Elex
-- Date: 2025-04-24 Thursday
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
local KingBiographyView_ui = class("KingBiographyView_ui")

--#ui propertys


--#function
function KingBiographyView_ui:create(owner, viewType, paramTable)
	local ret = KingBiographyView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingBiographyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingBiographyView_ui:initLang()
	LabelSmoker:setText(self.m_lbDes, "10010032")
	LabelSmoker:setText(self.m_labelTitle, "10010031")
end

function KingBiographyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingBiographyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingBiographyView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function KingBiographyView_ui:initTableView()
	TableViewSmoker:createView(self, "m_bookShelfTableView", "game.activity.KingBiography.KingBiographyCell", 1, 3, "KingBiographyCell")
end

function KingBiographyView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingBiographyView_ui

