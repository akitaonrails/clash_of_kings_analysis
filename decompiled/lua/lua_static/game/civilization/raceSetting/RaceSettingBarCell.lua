local iconWidth = 70
-------------------------------------------- RaceSettingBarCell Start --------------------------------------------
local RaceSettingBarCell = class("RaceSettingBarCell", function()
    return cc.Layer:create()
end)

function RaceSettingBarCell:create(barIndex , civilType , titleTxt)
    local ret = RaceSettingBarCell.new()
    Drequire("game.civilization.raceSetting.RaceSettingBarCell_ui"):create(ret)
    if ret:initView(barIndex , civilType , titleTxt) == false then
      return nil
    end
    return ret
end

function RaceSettingBarCell:initView( barIndex , civilType , titleTxt)
	if barIndex and civilType and titleTxt then
		self.m_barIndex = barIndex
    	self.ui.m_btnLabel1:setString(getLang(titleTxt))
    	if civilType == 1 then
    		self.ui.spr_bg_mid:setVisible(true)
            self.ui.spr_bg_vik1:setVisible(false)
            self.ui.spr_bg_vik2:setVisible(false)
    		self.ui.spr_bg_jp:setVisible(false)
            self.ui.spr_bg_cn:setVisible(false)
            self.ui.spr_bg_arab:setVisible(false)
    		self.ui.m_btnLabel1:setColor(cc.c3b(173,157,66))
    	elseif civilType == 2 then
    		self.ui.spr_bg_mid:setVisible(false)
            self.ui.spr_bg_vik1:setVisible(true)
            self.ui.spr_bg_vik2:setVisible(true)
    		self.ui.spr_bg_jp:setVisible(false)
            self.ui.spr_bg_cn:setVisible(false)
            self.ui.spr_bg_arab:setVisible(false)
    		self.ui.m_btnLabel1:setColor(cc.c3b(204, 204, 204))
    	elseif civilType == 3 then
    		self.ui.spr_bg_mid:setVisible(false)
            self.ui.spr_bg_vik1:setVisible(false)
            self.ui.spr_bg_vik2:setVisible(false)
    		self.ui.spr_bg_jp:setVisible(true)
            self.ui.spr_bg_cn:setVisible(false)
            self.ui.spr_bg_arab:setVisible(false)
    		self.ui.m_btnLabel1:setColor(cc.c3b(0, 0, 0))
        elseif civilType == 4 then 
            self.ui.spr_bg_mid:setVisible(false)
            self.ui.spr_bg_vik1:setVisible(false)
            self.ui.spr_bg_vik2:setVisible(false)
            self.ui.spr_bg_jp:setVisible(false)
            self.ui.spr_bg_cn:setVisible(true)
            self.ui.spr_bg_arab:setVisible(false)
            self.ui.m_btnLabel1:setColor(cc.c3b(156, 147, 99))
        elseif civilType == 5 then 
            self.ui.spr_bg_mid:setVisible(false)
            self.ui.spr_bg_vik1:setVisible(false)
            self.ui.spr_bg_vik2:setVisible(false)
            self.ui.spr_bg_jp:setVisible(false)
            self.ui.spr_bg_cn:setVisible(false)
            self.ui.spr_bg_arab:setVisible(true)
            self.ui.m_btnLabel1:setColor(cc.c3b(173,157,66))
    	end
        self.ui.m_lightSprite1:setVisible(false)
        self.m_civilType = civilType
    end
    return true
end
function RaceSettingBarCell:refreshCell(info , idx)
end

function RaceSettingBarCell:onEnter()
end

function RaceSettingBarCell:onExit()
end

function RaceSettingBarCell:setArrorRotate( angle )
    local rotateto1 = cc.RotateTo:create(0.3, angle)
    self.ui.m_btnSprite1:runAction(rotateto1)
    if angle == 90 then
        self.ui.m_lightSprite1:setVisible(true)
    else
        self.ui.m_lightSprite1:setVisible(false)
    end
end
function RaceSettingBarCell:onButtonChick(  )
	if self.m_barIndex then
		local pobj = CCDictionary:create()
        pobj:setObject(CCInteger:create(self.m_barIndex), "barIndex")
        pobj:setObject(CCInteger:create(self.m_civilType), "civilType")
		CCSafeNotificationCenter:postNotification("raceSetting_Bar_Clicked",pobj)
	end
end
-------------------------------------------- RaceSettingBarCell End --------------------------------------------

return RaceSettingBarCell