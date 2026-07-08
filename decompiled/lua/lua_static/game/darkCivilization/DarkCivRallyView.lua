-- @Author: yanwei
-- @Date:   2019-11-29 11:08:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2019-11-29 16:16:30
--集结功能
local CivFortressSuperRallyView = Drequire('game.CivFortress.CivFortressSuperRallyView')
local DarkCivRallyView = class('DarkCivRallyView', CivFortressSuperRallyView)

function DarkCivRallyView:create(cityIndex, marchType)
    local view = DarkCivRallyView.new()
    Drequire("game.CivFortress.CivFortressSuperRallyView_ui"):create(view, 0)
    if view:initView(cityIndex, marchType) == false then
        return nil
    end
    return view
end

function DarkCivRallyView:initView(cityIndex, marchType)
    self.super.initView(self, cityIndex)
    self.ui.m_descTxt:setString(getLang("9711764"))
    self.marchType = marchType
    return true
end

function DarkCivRallyView:doMarchDeploy(idx)
	-- 集结
	WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, self.marchType, idx, "", 0, 1.0, 1, false, 0, self.isPercentRally)
    PopupViewController:call("removePopupView", self)
end

return DarkCivRallyView