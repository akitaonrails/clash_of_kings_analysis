--[[
    新手任务通用界面-Cell
    NewUserActivityMainCell
]]

local NewUserActivityMainCell = class("NewUserActivityMainCell", cc.Layer)

local NewUserActivityMainController = require("game.NewUserActivity.NewUserActivityMainController")

function NewUserActivityMainCell:create(idx)
    local ret = NewUserActivityMainCell.new()
    Drequire("game.NewUserActivity.NewUserActivityMainCell_ui"):create(ret)
    ret:setUseTouchScale(true)
    return ret
end

function NewUserActivityMainCell:onEnter()
    self:registerEvents()
end

function NewUserActivityMainCell:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "NewUserActivityMainCell:onRefreshTipCount")
end

function NewUserActivityMainCell:registerEvents()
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
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "NewUserActivityMainCell:onRefreshTipCount")
end

function NewUserActivityMainCell:refreshTipCount( )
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
                        self.m_notiPic:setSpriteFrame(utils.getSafeSpriteFrame(pic_name, "new_func_Icon.png"))
                    else
                        local spr = utils.getSafeSprite(pic_name, "new_func_Icon.png")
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
        NewUserActivityMainController.setCellCurrentTipCount(self.m_info.index,num)
    end
end

function NewUserActivityMainCell:refreshCell(info, idx)
    self.m_info = info
    if not self.m_info then 
        return 
    end
    local spr = info.ctrl:getObjIcon()
    if spr == nil then
        spr = CCLoadSprite:call("createSprite", "monthcard_icon.png")
    end
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(spr)

    -- 名称
    self.ui.m_objName:setString(info.ctrl:getObjName())
    self:setSelectState(info.beSelect)

    self:refreshTipCount()
    self:registerEvents()
end

function NewUserActivityMainCell:getDataInfo()
    return self.m_info
end

function NewUserActivityMainCell:setSelectState(selectState)
    if not self.m_info then 
        return 
    end
    self.m_info.beSelect = selectState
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

    if self.m_info.ctrl.iconTouchCallback then
        self.m_info.ctrl:iconTouchCallback(self.m_info.key, self, selectState)
    end
end

return NewUserActivityMainCell