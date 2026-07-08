--@Description: 
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-04-21 15:07:40
--@LastEditors: HanXiaoQiang

local CallFriendsMainCell = class("CallFriendsMainCell",function() return cc.Layer:create() end)

function CallFriendsMainCell:create(idx)
    local viewSize = nil
    local cell = CallFriendsMainCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"CallFriendsMainCell.ccbi",0,viewSize,true,{})
    return cell
end

function CallFriendsMainCell:onEnter()
    self:registerEvents()
end

function CallFriendsMainCell:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, CALL_FRIENDS_MAIN_NOTIFI.UPDATE_RED)
end

function CallFriendsMainCell:registerEvents()
    local function onRefreshTipCount( ref )
        if not self._controller then 
            return 
        end
        if ref then 
            local table = dictToLuaTable(ref)
            if table then 
                local actType = atoi(table["type"])
                if actType and actType == self._controller:getObjType() then
                    self:refreshTipCount()
                end
            end
        end
    end
    local handler = self:registerHandler(onRefreshTipCount)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, CALL_FRIENDS_MAIN_NOTIFI.UPDATE_RED)
end

function CallFriendsMainCell:refreshTipCount( )
    if self._controller and self._controller then 
        local num = self._controller:getRedDotNum()
        local numIsStr = type(num) == "string"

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
        
    end
end

function CallFriendsMainCell:refreshCell(info , idx)
    self._controller = info
    if not self._controller then 
        return 
    end
    local spr = self._controller:getObjIcon()    
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(spr)

    -- 名称
    self.ui.m_objName:setString(self._controller:getObjName())
    self:setSelectState(self._controller:getSelectState())

    self:refreshTipCount()
    self:registerEvents()
end

function CallFriendsMainCell:getController()
    return self._controller
end

function CallFriendsMainCell:setSelectState(selectState)
    -- dump(selectState, "CallFriendsMainCell:setSelectState selectState is: ")
    if not self._controller then 
        return 
    end
    self._controller:setSelectState(selectState)
    self.ui.m_sprNode:setVisible(selectState)
    self.ui.m_sprNode:removeAllChildren()
    self.ui.m_sprNode:setRotation(45)
    local par1 = ParticleController:call("createParticle", "libaogolw")
    if par1 then 
        par1:setScale(1.05)
        self.ui.m_sprNode:addChild(par1)
    end
    
    if selectState then
        self.ui.m_objName:setColor(cc.c3b(244, 221, 105))        
    else
        self.ui.m_objName:setColor(cc.c3b(247, 231, 200))
    end
end


return CallFriendsMainCell