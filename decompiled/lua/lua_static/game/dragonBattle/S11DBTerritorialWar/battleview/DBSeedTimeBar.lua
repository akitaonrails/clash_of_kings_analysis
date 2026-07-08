--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                   战场内，准备阶段倒计时卡片                                    *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBSeedTimeBar = class("DBSeedTimeBar", cc.Node)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBSeedTimeBar:create()
    local view = DBSeedTimeBar.new()
    view:initView() 
    return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBSeedTimeBar:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    local bg = CCLoadSprite:call("createScale9Sprite", "time_green_bg.png");
    bg:setContentSize(cc.size(307, 142))
    bg:setAnchorPoint(ccp(0.5,0.5))
    self:addChild( bg )

    --处理下生命周期回调，只处理exit，为了关闭计时器
    local function onNodeEvent(event)
        if event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local title = cc.Label:createWithSystemFont(getLang("52525468"), "Helvetica", 20, cc.size(0.0,0))   
    title:setColor(cc.c3b(255, 255, 255))
    title:setAnchorPoint(ccp(0.5,0.5))
    title:setPositionY(18)
    self:addChild(title)
end

 --[[********************************************************************************************
 * setTime -- 设置倒计时结束时的时间戳，以 秒 为单位                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBSeedTimeBar:setTime(t)
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end

    if self.m_time == nil then 
        self.m_time = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))   
        self.m_time:setColor(cc.c3b(38, 174, 41))
        self.m_time:setAnchorPoint(ccp(0.5,0.5))
        self.m_time:setPositionY(-18)
        self:addChild(self.m_time)
    end

    self.leftTime = t - getTimeStamp()
    self.m_time:setString(CC_SECTOA(self.leftTime)) --52525468=准备阶段\n{0}
    if self.leftTime > 0 then 
        self.m_entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
    end
end

function DBSeedTimeBar:hidePanel()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

 --[[********************************************************************************************
 * updateLeftTime -- 更新倒计时                                                                  *
 *                                                                                             *
 *=============================================================================================]]
 function DBSeedTimeBar:updateLeftTime()

    if self.m_time == nil then 
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
        return
    end

    if self.leftTime > 1 and self.leftTime < 16 then 
        DBTerritorialWarController.getInstance():showCountDownPanel(self.leftTime)
    end
    self.m_time:setString(CC_SECTOA(self.leftTime))
    self.leftTime = self.leftTime - 1

    if self.leftTime < 0 then 
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
            if self ~= nil and tolua.isnull(self) == false and self:getParent() ~= nil then 
                self:removeFromParent()
            end
        end
    end
 end

 --[[********************************************************************************************
 * onExit -- 关闭当前倒计时板的时候，调用此会函数，取消倒计时操作                                       *
 *                                                                                             *
 *=============================================================================================]]
 function DBSeedTimeBar:onExit()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
 end

return DBSeedTimeBar