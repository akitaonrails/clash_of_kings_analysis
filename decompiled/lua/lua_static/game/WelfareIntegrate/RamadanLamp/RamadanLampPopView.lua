local RamadanLampPopView =class("RamadanLampPopView",function() return PopupBaseView:create() end)

function RamadanLampPopView:create(data)
    local view =RamadanLampPopView.new()
    Drequire('game.WelfareIntegrate.RamadanLamp.RamadanLampPopView_ui'):create(view,0)
    if view:initView(data) ==false then
        return nil
    end
    return view
end



function RamadanLampPopView:initView(data)
    self.ctrl =require("game.WelfareIntegrate.RamadanLamp.RamadanLampController").getInstance()
    self.ctrl:reqGetAward()
    self.data =data
    local cityInfo = WorldController:call('getCityInfoByIndex', data.cityIndex)
    --CCLoadSprite:call("loadDynamicResourceByName", "RamadanLamp_face")
    local data  = cityInfo:call('getLuaMap')
    local serverId =cityInfo:getProperty("tileServerId")
    self.ctrl:reqPopData(self.ctrl.point, serverId)


    self.touchLayer =cc.Layer:create()
    self:addChild(self.touchLayer,-1)

    local function touchHandle(eventType, x, y)
        if eventType =='began' then
            return self:onTouchBegan(x, y)
        elseif eventType =='moved' then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(true)
    --self:setData()

    return true
end

function RamadanLampPopView:setData()
    
    --按钮置灰判断
    if self.data.useTimes==self.data.dailyLimit then
        self.ui.m_btn:setEnabled(false)
    end


    if self.data.title then
        self.ui.m_lbTitle:setString(self.data.title)
    end

    if self.data.desc2 then
        self.ui.m_lbDesc2:setString(self.data.desc2)
    end

    local desc3 =  string.join("",getLang( self.ctrl:getDialogId(2) or "52247142"),self.ctrl.useTimes,"/",self.ctrl.dailyLimit)
    self.ui.m_lbDesc3:setString(desc3)
          

    if self.data.btnText then
        self.ui.m_lbBtn:setString(self.data.btnText)
    end

    if self.data.btnIsEnabled ~= nil then
        self.ui.m_btn:setEnabled(self.data.btnIsEnabled)
    end

    self:setRewardData()
end

function RamadanLampPopView:setRewardData()
    local cityInfo = WorldController:call('getCityInfoByIndex', self.data.cityIndex)
    CCLoadSprite:call("loadDynamicResourceByName", "RamadanLamp_face")
    local data  = cityInfo:call('getLuaMap')
    local rewardId =  data.rewardId
    local level = tonumber(data.level)+1 
     --spine 目前只有6个状态，超过第6个状态都用最后一个状态
     level = math.min(level , 6)
    local sprName =level ..".png"----"SD" .. level .."_.png"
    local spriteFrame =CCLoadSprite:call("loadResource", sprName)
    
    self.ui.m_ramadanLampSpr:setSpriteFrame(spriteFrame)
    --self.ui.m_ramadanLampSpr:setScale(1.4)
    -- local POS_TEMP = {{-215,44},{-215,44},{-229,23},{-266,-23},{-296,15},{-179,3}}
    -- local pos = POS_TEMP[level] or {0,0}
    -- self.ui.m_ramadanLampSpr:setPosition(ccp(pos[1],pos[2]))
    self.ui.m_lbDesc1:setString(getLang("52247145")..level)
    if rewardId then
        local arr = GlobalData:call('getCachedRewardData', rewardId)
        if nil == arr then
            GlobalData:call('shared'):call('requestRewardData', rewardId)
        else
            local rwdData = arrayToLuaTable(arr)
            for i = 1, math.min(3, #rwdData) do
                local itemId = rwdData[i].value.id
                self.ui["m_itemPicNode"..i]:removeAllChildren()
                CCCommonUtilsForLua:call('createGoodsIcon', tonumber(itemId), self.ui["m_itemPicNode"..i], CCSizeMake(88, 88))
                self.ui["m_itemText"..i]:setString(getLang(CCCommonUtilsForLua:getPropById(itemId, 'name')))
            end
            self.ui.m_itemPicNode4:removeAllChildren()
            local bg = CCLoadSprite:call('createSprite', 'tool_5.png')
            CCCommonUtilsForLua:call('setSpriteMaxSize', bg, 88, true)
            self.ui.m_itemPicNode4:addChild(bg)
            local icon = CCLoadSprite:call('createSprite', 'MonsterAttack_4.png')
            CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 88, true)
            self.ui.m_itemPicNode4:addChild(icon)
        end
    end
end


function RamadanLampPopView:onAttackButton()
    self.ctrl:reqMarch(self.ctrl.point,62)

    self:call('closeSelf')
end


function RamadanLampPopView:onEnter()
    registerScriptObserver(self, self.setData, 'RamadanLampPopView_data')
    registerScriptObserver(self, self.setRewardData, MSG_GET_REWARD_DETAIL_BACK)  
end

function RamadanLampPopView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)  
    unregisterScriptObserver(self, 'RamadanLampPopView_data')
end

function RamadanLampPopView:onTouchBegan(x, y)
    return true
end
function RamadanLampPopView:onTouchMoved(x, y)
end

function RamadanLampPopView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        self:call('closeSelf')
    end
end


return RamadanLampPopView