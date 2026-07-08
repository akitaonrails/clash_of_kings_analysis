-- @Author: tangwen
-- @Desc:   复选框 与localOneTimeFlag 结合
-- @Note:   None

local todayCheckBox = class("todayCheckBox",cc.Node)
utils.todayCheckBox = todayCheckBox

function todayCheckBox:ctor( title, key, duration, defaultSelected )
    utils.loadCCB( self, 'ccbi/TodayCheck.ccbi' )
    local lf = utils.getExtendClass( 'localOneTimeFlag' ):create(key,duration)
    self.m_localFlag = lf
    self.m_key = key

    self.m_off_x = self.m_checkBox:getPositionX() - self.m_checkBox:getContentSize().width / 2

    self.m_shareLab:setDimensions(0,20)
    self.m_shareLab:setString( title or '' )
    if defaultSelected and string.isNilOrEmpty(lf:getSavedStr()) then
        self:setState(true)
    else
        self:setState(not not lf:getFlag())
    end
end

function todayCheckBox:setState( in_check )
    self.m_in_check_state = in_check
    self.m_checkBox:setVisible( in_check )
end

function todayCheckBox:getState(  )
    return self.m_in_check_state
end

function todayCheckBox:onClickCheckBox( pSender )
    local next_state = not self.m_in_check_state
    self:setState(next_state)

    self.m_localFlag:reset()
    self.m_localFlag:setFlag(next_state)
end

function todayCheckBox:getFlagIns(  )
    return self.m_localFlag
end

function todayCheckBox:getCheckState(  )
    return self.m_in_check_state
end

function todayCheckBox:setPositionOnCenter( pos )
    local text_len = self.m_shareLab:getContentSize().width
    local all_len = self.m_checkBox:getContentSize().width + text_len
    self:setPosition(cc.p(pos.x - (all_len + self.m_off_x)/2,pos.y))
end

function todayCheckBox:setCheckBoxBg( frame_name,tscale )
    local sf = utils.getSafeSpriteFrame(frame_name,"blank.png")
    self.m_checkBg:setSpriteFrame(sf)
    if tscale then
        self.m_checkBg:setScale(tscale)
    end
end

function todayCheckBox:getSharedLabel(  )
    return self.m_shareLab
end

return todayCheckBox