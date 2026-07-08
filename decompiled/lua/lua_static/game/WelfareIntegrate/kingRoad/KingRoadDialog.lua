--[[ 
    王者之路介绍界面
    2019.2.26   Awen
 ]]
local KingRoadDialog = class("KingRoadDialog", 
	function()
        return PopupBaseView:create()
	end)
KingRoadDialog.__index =  KingRoadDialog

function KingRoadDialog:create()
 local view = KingRoadDialog.new()
    Drequire("game.WelfareIntegrate.kingRoad.KingRoadDialog_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return false
end

function KingRoadDialog:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    return true
end

function KingRoadDialog:onClickBtnGoto()
    self.ui.m_nodeBg:setVisible(false)
    self.ui.m_nodeTitle:setVisible(false)
    self.ui.m_btnGoto:setVisible(false)
    
    local _targetNode = UiCompoentControoller.getGuideNodeByKey("LUA_UI_WelfareIntegrateIcon")
    if _targetNode then
        local _targetPos = cc.p(_targetNode:getPosition())
        CCDirector:sharedDirector():convertToGL(_targetPos)
        local _targetPos2 = _targetNode:getParent():convertToWorldSpace(_targetPos);
        local _targetPos3 = self.ui.m_logo:getParent():convertToNodeSpace(_targetPos2)

        local _dealt = 0.5
        local _move = cc.MoveTo:create(_dealt, _targetPos3)
        local _scale = cc.ScaleTo:create(_dealt, 0.05)
        local _spawn = cc.Spawn:create(_scale, _move)
        local function callback()
            PopupViewController:call('removePopupView', self)
        end
        local _callback = cc.CallFunc:create(callback)
        self.ui.m_logo:runAction(cc.Sequence:create(_spawn, _callback))
    else
        PopupViewController:call('removePopupView', self)
    end
end

return KingRoadDialog