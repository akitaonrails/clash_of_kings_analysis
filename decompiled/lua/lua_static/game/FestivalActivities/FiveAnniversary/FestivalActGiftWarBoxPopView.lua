local FestivalActGiftWarBoxPopView =
    class(
    'FestivalActGiftWarBoxPopView',
    function()
        return PopupBaseView:create()
    end
)

--- --------数据格式 例子
-- local data = {}
--  data.title = ""
--  data.desc1 =  ""
--  data.desc2 = ""
--  data.title1 = ""
--  data.desc3 =""
--  data.btnText =""
--  data.btnPic = ""

local FestivalActGiftWarBoxCmd = class('FestivalActGiftWarBoxCmd', LuaCommandBase)
function FestivalActGiftWarBoxCmd.create(index, marchType)
    local ret = FestivalActGiftWarBoxCmd.new()
    ret:initWithName('world.march')
    ret:putParam('point', CCInteger:create(atoi(index)))
    ret:putParam('type', CCInteger:create(atoi(marchType)))

    local key = index .. '1021' .. ((marchType + 1) * 1000) .. 'wNSc5Mm8YwiOhAab'
    local md5Key = c_calculateMd5(key)
    ret:putParam('marchKey', CCString:create(md5Key))
    ret:send()
end

function FestivalActGiftWarBoxCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)   
    if type(tbl) == 'boolean' then
        return tbl
    end

    return true
end

function FestivalActGiftWarBoxPopView:create(data)   
    local view = FestivalActGiftWarBoxPopView.new()
    Drequire('game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView_ui'):create(view, 0)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function FestivalActGiftWarBoxPopView:initView(data)
    CCLoadSprite:call('loadDynamicResourceByName', 'monster_alliance_boss_face')
    self.iconNodes = {self.ui.m_itemPicNode1, self.ui.m_itemPicNode2, self.ui.m_itemPicNode3, self.ui.m_itemPicNode4}
    self.itemTexts = {self.ui.m_itemText1, self.ui.m_itemText2, self.ui.m_itemText3, self.ui.m_itemText4}
    self.data = data  
	
	--气球大作战活动,图集跟活动走,这里加一下
	if data.isQiqiu then
		local controller = require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance()
		local actObj = ActivityController:call("getInstance"):call("getActObj", controller.activityId)
		if actObj  then
			actObj:loadActivityRes()
		end
	end

    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer, -1)

    local function touchHandle(eventType, x, y)
        if eventType == 'began' then
            return self:onTouchBegan(x, y)
        elseif eventType == 'moved' then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(true)
    self:setData()
    self:setParticle()

    return true
end

function FestivalActGiftWarBoxPopView:setData()
    if self.data.controller and  self.data.controller.todayLeftCount then
        self.data.leftCount = self.data.controller.todayLeftCount
        self.data.desc1 = getLang('650342',  self.data.leftCount)
    end
   

    if self.data.title then
        self.ui.m_lbTitle:setString(self.data.title)
    end
    if self.data.desc1 then
        self.ui.m_lbDesc1:setString(self.data.desc1)
    end
    if self.data.desc2 then
        self.ui.m_lbDesc2:setString(self.data.desc2)
    end
    if self.data.title1 then
        self.ui.m_lbTitle1:setString(self.data.title1)
    end
    if self.data.desc3 then
        self.ui.m_lbDesc3:setString(self.data.desc3)
    end

    if self.data.btnText then
        self.ui.m_lbBtn:setString(self.data.btnText)
    end

    if self.data.pic then
        local pic = CCLoadSprite:call('createSprite', self.data.pic)
        self.ui.m_iconNode:addChild(pic)
        self.ui.m_iconNode:setScale(0.8)

        if self.data.picPos then
            local pos = string.split(self.data.picPos, ',')
            if #pos > 1 then
                pic:setPosition(cc.p(pos[1], pos[2]))
            end
        end

        if self.data.picScale then
            pic:setScale(self.data.picScale)
        end
    end

    if self.data.btnPic then
        self.ui.m_btnPic:removeAllChildren()
        local sf = CCLoadSprite:call('getSF', self.data.btnPic)
        if sf then
            local pic = CCLoadSprite:call('createSprite', self.data.btnPic)
            self.ui.m_btnPic:addChild(pic)
        else
        end
    end 

    if self.data.btnIsEnabled ~= nil then
        self.ui.m_btn:setEnabled(self.data.btnIsEnabled)
    end

    self:setRewardData()
end

function FestivalActGiftWarBoxPopView:setRewardData()
    local cityInfo = WorldController:call('getCityInfoByIndex', self.data.cityIndex)
    local rewardIds = cityInfo and cityInfo:call('getLuaMap').rewardId or ''
    if self.data.rewardId  then
         rewardIds = self.data.rewardId
     end 
    local rewardIdTbl = string.split(rewardIds, ';')

    if #rewardIdTbl > 0 then
        local arr = GlobalData:call('getCachedRewardData', rewardIdTbl[1])
        if nil == arr then
            GlobalData:call('shared'):call('requestRewardData', rewardIdTbl[1])
        else
            local rwdData = arrayToLuaTable(arr)
            for i = 1, math.min(3, #rwdData) do
                local itemId = rwdData[i].value.id
                self.iconNodes[i]:removeAllChildren()
                CCCommonUtilsForLua:call('createGoodsIcon', tonumber(itemId), self.iconNodes[i], CCSizeMake(88, 88))
                self.itemTexts[i]:setString(getLang(CCCommonUtilsForLua:getPropById(itemId, 'name')))
            end
            self.iconNodes[4]:removeAllChildren()
            local bg = CCLoadSprite:call('createSprite', 'tool_5.png')
            CCCommonUtilsForLua:call('setSpriteMaxSize', bg, 88, true)
            self.iconNodes[4]:addChild(bg)
            local icon = CCLoadSprite:call('createSprite', 'MonsterAttack_4.png')
            CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 88, true)
            self.iconNodes[4]:addChild(icon)
        end
    end
end

function FestivalActGiftWarBoxPopView:setParticle()
    for i = 1, 4 do
        local particle1 = ParticleController:call('createParticle', string.format('UiFire_%d', i))
        self.ui.m_fireNode1:addChild(particle1)
        local particle2 = ParticleController:call('createParticle', string.format('UiFire_%d', i))
        self.ui.m_fireNode2:addChild(particle2)
    end
end



function FestivalActGiftWarBoxPopView:onAttackButton()
    if self.data.itemId then
        local toolInfo = ToolController:call('getToolInfoForLua', tonumber(self.data.itemId))
        local cnt = toolInfo == nil and 0 or toolInfo:call('getCNT')
        if cnt <= 0 then
            CCCommonUtilsForLua:call('flyText', getLang('102198'))
            return
        end
    end
    --礼物大作战
    if self.data.leftCount and self.data.leftCount <= 0 then
        CCCommonUtilsForLua:call('flyText', getLang('650342', 0))
        return
    end

    ---气球
    if self.data.isQiqiu then
        local point = require('game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr').getInstance().point
        if point == 0 then
            CCCommonUtilsForLua:call('flyHint', '', '', getLang('670481'))
        end
    end 
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")  
    for k, v in pairs(marchInfo) do       
        if v:getProperty("ownerType") == PlayerType.PlayerSelf  and  v:getProperty("marchType") == self.data.matchType then                 
            CCCommonUtilsForLua:call('flyHint', '', '', getLang('670706'))
            return
        end        
    end
    FestivalActGiftWarBoxCmd.create(self.data.cityIndex, self.data.matchType)
    self:call('closeSelf')
end

function FestivalActGiftWarBoxPopView:onEnter()
    registerScriptObserver(self, self.setRewardData, MSG_GET_REWARD_DETAIL_BACK)   
    if self.data.msg then
        registerScriptObserver(self, self.setData,self.data.msg )     
    end
   
end

function FestivalActGiftWarBoxPopView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)  
    if self.data.msg then
       unregisterScriptObserver(self, self.data.msg)   
    end
     
end

function FestivalActGiftWarBoxPopView:onTouchBegan(x, y)
    return true
end
function FestivalActGiftWarBoxPopView:onTouchMoved(x, y)
end

function FestivalActGiftWarBoxPopView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        self:call('closeSelf')
    end
end

return FestivalActGiftWarBoxPopView
