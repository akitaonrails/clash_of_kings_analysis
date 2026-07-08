local HolyLandBattlePowerDlg = class("HolyLandBattlePowerDlg", PopupBaseView)

function HolyLandBattlePowerDlg:create( data)
    local view = HolyLandBattlePowerDlg.new()
    Drequire("game.holyland.ui.HolyLandBattlePowerDlg_ui"):create(view, 1)
    view:initView(data)
	return view
end

function HolyLandBattlePowerDlg:initView(data)
    self.ui.m_pTitleLabel:setString(getLang("53108166"))

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    if table.isNilOrEmpty(data) then
        return
    end
    self.ui.m_lordLab:setString(getLang("53108127"))
    self.ui.m_dragonLab:setString(getLang("53108128"))
    self.ui.m_heroLab:setString(getLang("53108129"))
    self.ui.m_skillLab:setString(getLang("53108130"))
    self.ui.m_soliderLab:setString(getLang("53108131"))

    self.ui.m_lordValueLab:setString(data.basePower)
    self.ui.m_dragonValueLab:setString(data.petDragonPower)
    self.ui.m_heroValueLab:setString(data.generalPower)
    self.ui.m_skillValueLab:setString(data.battleBookPower)
    self.ui.m_soilderValueLab:setString(data.soilderPower)
end

function HolyLandBattlePowerDlg:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    if not isTouchInsideVis( self.ui.m_touchNode, x, y) then
        return true
    end
    return false
end

function HolyLandBattlePowerDlg:onTouchMoved(x, y)
end

function HolyLandBattlePowerDlg:onTouchEnded(x, y)
    if not isTouchInsideVis( self.ui.m_touchNode, x, y)  then
        if self.ui.m_touchNode then
			 self:call("closeSelf")
		end
    end
end

function HolyLandBattlePowerDlg:onCancel()
   
    self:call("closeSelf")
end

return HolyLandBattlePowerDlg