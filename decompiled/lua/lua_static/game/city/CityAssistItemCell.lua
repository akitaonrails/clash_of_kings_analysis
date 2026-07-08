--[[ 
    领地辅助单元格
	2019.9.19   Awen
 ]]
local CityAssistItemCell = class("CityAssistItemCell", function () return cc.Layer:create() end)

local EFFECT_VALUE_DRAGON_TOWER = 6000 -- 付费用：龙塔试炼（含扫荡）奖励提高
local EFFECT_VALUE_HERO_PVE = 6001 -- 付费用：英雄试炼（含扫荡）奖励提高

function CityAssistItemCell:create(data)
	local cell = CityAssistItemCell.new()
    Drequire("game.city.CityAssistItemCell_ui"):create(cell)
    cell:initCell(data)
    return cell	
end

function CityAssistItemCell:initCell(data)
    -- dump(data, 'CityAssistItemCell:initCell')
    if data == nil then return end
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    
    self.v_data = data
    self.v_isOpen = atoi(data.isOpen)
    
    -- 标题
    local _title = getLang(data.title)
    if self.v_data.type == "1" and self.v_data.extra then     --1=英雄试炼
        if self.v_data.extra.maxPassedGroupId == "1" then
            _title = _title .. "-" .. getLang("2910529")   --2910529=简单
        elseif self.v_data.extra.maxPassedGroupId == "2" then
            _title = _title .. "-" .. getLang("2910530")   --2910530=普通
        elseif self.v_data.extra.maxPassedGroupId == "3" then
            _title = _title .. "-" .. getLang("2910531")   --2910531=困难
        end
    end
    self.ui.m_labelTitle:setString(_title)

    -- 图标
    self.ui.m_nodeIcon:removeAllChildren()
    local _iconName = data.icon and data.icon..".png"
    local _frame = CCLoadSprite:call("getSF", _iconName)
    if _frame == nil then
        _iconName = "Ranking_icon.png"
    end
    local _iconSpr = CCLoadSprite:createSprite(_iconName)
    CCCommonUtilsForLua:call('setSpriteMaxSize', _iconSpr, 130, true)
    self.ui.m_nodeIcon:addChild(_iconSpr)

    self:refresh()
end

-- 刷新
function CityAssistItemCell:refresh()
    -- 月卡倍率
    if atoi(self.v_data.multiply) > 1 then
        self.ui.m_nodeMonth:setVisible(true)
        self.ui.m_labelMultiply:setString("x"..self.v_data.multiply)

        local _isActive
        if self.v_data.type == "1" then     --1=英雄试炼
            _isActive = CCCommonUtilsForLua:call("getEffectLeftTimeByNum", EFFECT_VALUE_HERO_PVE) > 0
        elseif self.v_data.type == "2" then --2=龙塔试炼
            _isActive = CCCommonUtilsForLua:call("getEffectLeftTimeByNum", EFFECT_VALUE_DRAGON_TOWER) > 0
        end
        local _frameName = _isActive and "flag_red.png" or "flag_gray.png"
        local _frame = CCLoadSprite:call("getSF", _frameName)
        if _frame then
            self.ui.m_sprMultiply:setSpriteFrame(_frame)
        end
    else
        self.ui.m_nodeMonth:setVisible(false)
    end

    self.ui.m_nodePro:setVisible(false)
    self.ui.m_nodeCD:setVisible(false)
    if self.v_isOpen == 1 then
        -- 已开启，并解锁
        self.ui.m_nodeClose:setVisible(false)
        
        if self.v_data.showType == "1" then -- 进度
            self.ui.m_nodePro:setVisible(true)
            
            local _cur = math.max(0, atoi(self.v_data.cur))
            local _target = math.max(1, atoi(self.v_data.target))
            _target = math.max(_cur, _target)
            local _process = _cur / _target
            self.ui.m_proSprite:setScaleX(_process)
            self.ui.m_labelProcess:setString(string.format("%.f%%", _process * 100))

            self.ui.m_labelRate:setString(getLang("102173", _cur, self.v_data.target))  --102173={0}/{1}
            self.ui.m_nodeDone:setVisible(_cur >= _target)

            if self.v_data.extra and _cur < _target then
                local _icon, _price
                if self.v_data.type == "1" then     --1=英雄试炼
                    -- 是否通过关
                    if self.v_data.extra.maxPassedGroupId == "0" then
                        self.ui.m_labelCondition:setVisible(true)
                    else
                        self.ui.m_labelCondition:setVisible(false)
                        local isUseItem = true
                        if CCCommonUtilsForLua:isFunOpenByKey("herotrial_sweep_close") then --是否废掉扫荡卷
                            isUseItem = getToolCount(self.v_data.extra.priceItemId) > 0
                        end
                        if isUseItem then
                            if self.v_data.extra.priceItemId and self.v_data.extra.priceItemCount then
                                CCLoadSprite:call("loadDynamicResourceByName", "goods")
                                local _goodsIcon = CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.v_data.extra.priceItemId, "icon")
                                _icon = CCLoadSprite:createSprite(_goodsIcon .. ".png")
                                _price = self.v_data.extra.priceItemCount
                            end
                        else
                            if self.v_data.extra.priceGold then
                                _icon = CCLoadSprite:createSprite("ui_gold.png")
                                _price = self.v_data.extra.priceGold
                            end
                        end
                    end
                end
                if _icon and _price then
                    CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 30, false)
                    self.ui.m_nodePriceIcon:removeAllChildren()
                    self.ui.m_nodePriceIcon:addChild(_icon)
                    self.ui.m_labelPrice:setString(_price)
                    self.ui.m_nodePrice:setVisible(true)
                end
            else
                self.ui.m_nodePrice:setVisible(false)
            end        

        elseif self.v_data.showType == "2" then -- 倒计时
            self.ui.m_nodeCD:setVisible(true)

            if self.v_data.waiting then
                self.ui.m_labelCD:setString("")
            else
                self:refreshCD()
                if atoi(self.v_data.stamp) > getTimeStamp() then
                    if self.v_scheduleId then
                        unscheduleLuaScriptFunc(self.v_scheduleId)
                        self.v_scheduleId = nil
                    end
                    self.v_scheduleId = scheduleLuaScriptFunc(self, self.refreshCD)
                    -- if self.v_scheduleId then
                    --     self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
                    -- end
                    -- self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshCD() end, 1, false)
                end
            end
        end

        -- 等待菊花
        if self.v_data.waiting then
            self.v_waiting = GameController:call("showWaitInterface1", self.ui.m_nodeWaiting)
        elseif self.v_waiting then
            self.v_waiting:call("remove")
            self.v_waiting = nil
        end
    else
        -- 未开启或未解锁
        self.ui.m_nodeClose:setVisible(true)
        if self.v_isOpen == 2 then
            self.ui.m_labelClose:setString(getLang("2910514")) --2910514=未解锁
        else
            self.ui.m_labelClose:setString(getLang("400001")) --400001=即将开启
        end
    end
end

function CityAssistItemCell:setRefresh(data)
    if data then
        local _type = tolua.cast(data,"CCString"):getCString()
        if _type == self.v_data.type then
            self:refresh()
        end
    end
end

-- 刷新cd
function CityAssistItemCell:refreshCD()
    local _stamp = atoi(self.v_data.stamp) - getTimeStamp()
    if _stamp >= 0 then
        self.ui.m_labelCD:setColor(cc.c3b(236, 220, 170))
        self.ui.m_labelCD:setString(format_time(_stamp))
    else
        self.ui.m_labelCD:setColor(cc.c3b(124, 230, 87))
        self.ui.m_labelCD:setString(getLang("133251"))  --133251=可领取
        CCSafeNotificationCenter:postNotification("CityAssistView:refreshBtn")
        if self.v_scheduleId then
            unscheduleLuaScriptFunc(self.v_scheduleId)
            self.v_scheduleId = nil
        end
        -- if self.v_scheduleId then
        --     self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        -- end
    end
end

function CityAssistItemCell:onEnter()
    registerScriptObserver(self, self.setRefresh, "CityAssistItemCell:setRefresh")
end

function CityAssistItemCell:onExit()
    unregisterScriptObserver(self, "CityAssistItemCell:setRefresh")
    if self.v_scheduleId then
        unscheduleLuaScriptFunc(self.v_scheduleId)
        self.v_scheduleId = nil
    end
    -- if self.v_scheduleId then
    --     self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    -- end
end


function CityAssistItemCell:onTouchBegan(x, y)
    -- Dprint("CityAssistItemCell:onTouchBegan. x="..x..'  y='..y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.v_data and self.v_isOpen == 1 and isTouchInsideVis(self.ui.m_bg, x, y) then
        return true
    end
    return false
end

function CityAssistItemCell:onTouchMoved(x, y)
    -- Dprint("CityAssistItemCell:onTouchMoved. x="..x..'  y='..y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function CityAssistItemCell:onTouchEnded(x, y)
    -- Dprint("CityAssistItemCell:onTouchEnded ")
    if self.touchMoved then
        return 
    end
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.v_data.gotype, self.v_data.go)
end
    

return CityAssistItemCell