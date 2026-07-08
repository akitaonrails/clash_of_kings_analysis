-- @Author: tangwen
-- @Date:   2019-12-19 23:46:48
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-25 17:49:06

local VipDukeHead = class("VipDukeHead")
function VipDukeHead:ctor( ui_ins, data )
    self.m_ui_ins = ui_ins
    self.m_data = data

    ui_ins.m_midDesTxt:setString(getLang("350470"))
    self:makeSpine()

    ui_ins.m_leftBtn:addHandleOfControlEvent(utils.handler( self, self.onShopClick, ui_ins.m_leftBtn ) , 
        cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    ui_ins.m_rightBtn:addHandleOfControlEvent(utils.handler( self, self.onBuyClick, ui_ins.m_rightBtn ) , 
        cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    local buttonTextArr = {
        {ui_ins.m_leftBtnTxt,getLang("350169")},
        {ui_ins.m_rightBtnTxt,getLang( "111910" )},
    }

    for _,v in ipairs(buttonTextArr) do
        v[1]:setString( v[2] )
    end

    self:refresh(data)

end

function VipDukeHead:getMgrIns(  )
    return self.m_ui_ins:getMgrIns()
end

function VipDukeHead:refresh( data )
    if table.isNilOrEmpty( data ) then
        return
    end
    local nowLevel = data.nowLevel

    local name = self:getMgrIns():getDukeNameByLevel(data.nowLevel)
    self.m_ui_ins.m_svipLevelTxt:setString(name)

    self.m_ui_ins.m_progTxt:setString( getLang( '350469' ) )

    local nowLevelInfo = table.find( data.nobilityArray, function ( cur )
        return cur.level == nowLevel
    end )

    assert(nowLevelInfo,'no level for ' .. nowLevel)
    local goalPro = nowLevelInfo.exp
    local nowPro = data.nowExp
    self.m_ui_ins.m_pointTxt:setString(goalPro == "0" and "MAX" or string.join( '/', nowPro,goalPro ))
    local ts = math.numInRange((tonumber(nowPro) or 0 ) / (tonumber(goalPro) or 1),0,1)
    self.m_ui_ins.m_barSpr:setScaleX(ts)
end

function VipDukeHead:makeSpine(  )
    local iconImage = self.m_iconImage
    if not iconImage then
        iconImage = utils.getSafeSprite( 'duke_02.png', 'blankFrame.png' )
        self.m_iconImage = iconImage
        self.m_ui_ins.m_spineNode:addChild(iconImage)
    end

    local iconSpine = self.m_iconSpine
    if not iconSpine then
        iconSpine = utils.createSpine( "VipDukeSys_face", "animation" )
        if iconSpine then
            self.m_iconSpine = iconSpine
            self.m_ui_ins.m_spineNode:addChild(iconSpine)
        end
    end

end

function VipDukeHead:onBuyClick( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end
    self.m_ui_ins:onBuyClick(pSender)
end

function VipDukeHead:onShopClick( pSender )
    if utils.delayClickBtn(pSender,0.5) then
        return
    end

    self.m_ui_ins:onShopClick(pSender)
end

return VipDukeHead