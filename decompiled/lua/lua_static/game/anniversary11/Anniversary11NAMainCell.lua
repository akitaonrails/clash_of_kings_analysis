local Anniversary11NAMainCell = class("Anniversary11NAMainCell",
    function()
        return cc.Layer:create()
    end
)
Anniversary11NAMainCell.__index = Anniversary11NAMainCell
local Anniversary11NewArmyCtl = require("game.anniversary11.Anniversary11NewArmyCtl").getInstance()

function Anniversary11NAMainCell:create(idx)
    local ret = Anniversary11NAMainCell.new()
    utils.getExtendClass( 'Template_ui' ):create(ret,'Anniversary11NAMainCell.ccbi',0,nil,true)
    ret:setUseTouchScale(true)
    return ret
end

function Anniversary11NAMainCell:onEnter()
    self:registerEvents()
end

function Anniversary11NAMainCell:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, MSG_UPDATE_ANNI11_TIP_COUNT_A)
end

function Anniversary11NAMainCell:registerEvents()
    local function onRefreshTipCount( ref )
        if not self.m_info then 
            return 
        end
        if ref then 
            local table = dictToLuaTable(ref)
            if table then 
                local ctlName = table["1"]
                if ctlName and ctlName == self.m_info.key then
                    self:refreshTipCount()
                end
            end
        end
    end
    local handler = self:registerHandler(onRefreshTipCount)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_UPDATE_ANNI11_TIP_COUNT_A)
end

function Anniversary11NAMainCell:refreshTipCount( )
    if self.m_info and self.m_info.ctrl then 
        local num = self.m_info.ctrl:getTipsCount()
        local numIsStr = type(num) == "string"
        if numIsStr == false and atoi(num) > 0 then
            if FunOpenController:isUnlock(self.m_info.key) == false then
                num = 0
            end
        end

        if self.m_notiPic then
            self.m_notiPic:setVisible(false)
        end

        if num and (numIsStr or num > 0 ) then
            self.ui.m_questTipBG:setVisible(true)
            self.ui.m_questTipNum:setVisible(true)

            if numIsStr then
                local show_str = num
                local isPic = string.find(show_str,'.png')
                if isPic then
                    self.ui.m_questTipNum:setVisible(false)
                    local pic_arr = string.split(show_str,'|')
                    local pic_name = pic_arr[1]
                    local act_name = pic_arr[2]
                    if self.m_notiPic then
                        self.m_notiPic:setVisible(true)
                        self.m_notiPic:setSpriteFrame(utils.getSafeSpriteFrame(pic_name,"new_func_Icon.png"))
                    else
                        local spr = utils.getSafeSprite(pic_name,"new_func_Icon.png")
                        local px,py = self.ui.m_questTipNum:getPosition()
                        local pa = self.ui.m_questTipNum:getParent()
                        spr:setPosition(cc.p(px,py))
                        pa:addChild(spr)

                        spr.m_oriPos = cc.p(px,py)

                        self.m_notiPic = spr
                    end

                    if act_name and self.m_notiPic then
                        if act_name == 'up_down' then
                            local oriPos = self.m_notiPic.m_oriPos
                            self.m_notiPic:stopAllActions()
                            self.m_notiPic:setPosition(oriPos)
                            self.m_notiPic:runAction(utils.getUpDownAction(oriPos.x,oriPos.y+5,oriPos.y))
                        end
                    end
                else
                    self.ui.m_questTipNum:setString(tostring(num))
                end
            else
                self.ui.m_questTipNum:setString(tostring(num))
            end
        else
            self.ui.m_questTipBG:setVisible(false)
            self.ui.m_questTipNum:setVisible(false)
        end

        if numIsStr then
            num  = 1
        end
        Anniversary11NewArmyCtl:setCellCurrentTipCount(self.m_info.index,num)
    end
end

function Anniversary11NAMainCell:refreshCell(info, idx)
    self.m_info = info
    if not self.m_info then 
        return 
    end
    local spr = info.ctrl:getObjIcon()
    if spr == nil then
        local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
        spr = tpic
    end

    
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(spr)

    self.ui.m_objName:setString(info.ctrl:getObjName())
    self:setSelectState(info.beSelect)

    self:refreshTipCount()
    self:registerEvents()

    local bgName = (info.countMax == info.index ) and  "anni11NA_top_select_2.png"  or "anni11NA_top_select_0.png"

    local sf = CCLoadSprite:call("getSF",bgName)
    if  sf then
        self.ui.m_spriteBg:setSpriteFrame(sf)
    end 
end

function Anniversary11NAMainCell:getDataInfo()
    return self.m_info
end

function Anniversary11NAMainCell:setSelectState(selectState)
    if not self.m_info then 
        return 
    end
    self.m_info.beSelect = selectState
    self.ui.m_beSelectSpr:setVisible(selectState)
    
    if selectState then
        self.ui.m_objName:setColor(cc.c3b(236, 220, 170))
        LogController:postEventLog("Anniversary11PageCell", { key = self.m_info.key, TIME = getTimeStamp() })
    else
        self.ui.m_objName:setColor(cc.c3b(150, 137, 109))
    end

    if self.m_info.ctrl.iconTouchCallback then
        self.m_info.ctrl:iconTouchCallback(self.m_info.key, self, selectState)
    end
end

return Anniversary11NAMainCell