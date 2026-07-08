local HolyLandQueueCell = class("HolyLandQueueCell", cc.Layer)

function HolyLandQueueCell:create()
    local cell = HolyLandQueueCell.new()
    Drequire("game.holyland.ui.HolyLandQueueCell_ui"):create(cell, 0)
    return cell
end

function HolyLandQueueCell:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
end

function HolyLandQueueCell:refreshQueueData(queueData)
    self.m_queueData = queueData
    self.ui.m_pCommissionSP:setVisible(queueData.commissionState ~= 0)
    local heroInfo = HeroManager.getHeroInfoById(queueData.general.generalId)
    if heroInfo then
         local picName = heroInfo.pic
            --【Awen】英雄换装
        if (CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng")) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(heroId), "heroId")
            -- LuaController::getInstance()->fireEventRef("onHeroSkinEvent", "isHeroEquipSkin", &dict);
            require("game.hero.HeroSkinManager").getInstance():fireCommonEvent("isHeroEquipSkin", dict)

            local status = 0
            if (dict:objectForKey("isEquip")) then
                status = dict:valueForKey("isEquip"):intValue()
            end
            if(status == 1 and dict:objectForKey("skinId")) then
                picName = picName..dict:valueForKey("skinId"):getCString()
            end
        end

        picName = picName..".png"
        if (CCLoadSprite:call("getSF", picName) == nil) then
            picName = "hero_head_1.png"
        end

        self.ui.m_pIcon:setSpriteFrame(picName)
    else
        return
    end

    self:initTouchEvent()
end

function HolyLandQueueCell:setCallBack(callback)
    self.m_callback = callback
end

function HolyLandQueueCell:initTouchEvent()
    local function touchHandle( eventType, x, y )
        if type(x) ~= "number" then return end
        if eventType == "began" then
            self.pressDownPos = ccp(x,y)
            return touchInside(self.ui.m_pTouchLayer, x, y)
        elseif eventType == "ended" then
            if touchInside(self.ui.m_pTouchLayer, x, y) and ccpDistance(self.pressDownPos, ccp(x, y)) < 5 and self.m_callback then
                self.m_callback(self.m_queueData, self:convertToWorldSpace(ccp(0,0)))
                self.pressDownPos = nil
                return true
            end
            return false
        end
    end

    self.ui.m_pTouchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_pTouchLayer:setTouchEnabled(true)
    self.ui.m_pTouchLayer:setSwallowsTouches(false)
end


function HolyLandQueueCell:update(dt)
    local marchInfo = self.ctrl:getUserByUid(self.uuid)
    if not marchInfo then return end

    local now = WorldController:call("getTime")

    local startTime = 0
    local endTime = 0

    startTime = marchInfo.startTime
    endTime = marchInfo.endTime
   

    local leftTime = endTime - now
    leftTime = leftTime > 0 and leftTime or 0
    
    local totalTime = endTime - startTime
    -- local scale = 1 - leftTime / totalTime
    -- scale = scale < 1 and scale or 1
    -- self.ui.m_bar:setScaleX(scale)

    self.ui.m_timeLabel:setString(format_time_q(leftTime / 1000))
end

function HolyLandQueueCell:onCancelClick()
    
end

function HolyLandQueueCell:onEnter()
    
end

function HolyLandQueueCell:onExit()
    
end

return HolyLandQueueCell

