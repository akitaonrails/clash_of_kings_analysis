-- @Author:fenghaibin 
-- @Date: 2020-07-06
-- @Description: 新日进斗金主页面

local BuyPackgeDailyNewView = class("BuyPackgeDailyNewView", function() return cc.Layer:create() end)
BuyPackgeDailyNewView.__index =  BuyPackgeDailyNewView
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function BuyPackgeDailyNewView:create(viewSize, actId)
    local view = BuyPackgeDailyNewView.new()
   -- 
   local offestY = 0
   if  actId == "57486" then
     viewSize = GlobalDataCtr.setViewCokPaymentLayerSize(viewSize,66)
     offestY=  15
   end 
    utils.getExtendClass( "Template_ui" ):create(view,"BuyPackgeDailyNewView.ccbi",0,viewSize,true,
    { "onFreeBoxBtn", 'onClickWish', 'onClickBtnInfo' })
     view.ctl = require("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyMgr").getInstance(actId)
   if offestY ~= 0 then 
    GlobalDataCtr.setViewCokPaymentLayerOffestY(view.ui.m_rootNode,offestY)
   end 
   
    if view:initView(actId) then
        return view
    end
    return false
end

-- 57486 正常日进斗金。
-- 57670 新服版日进斗金。
function BuyPackgeDailyNewView:initView(actId)
    self.m_actId = actId
    -- dump(self.m_actId, "self.m_actId is:")
    self.ui.m_bottomDesTxt:setString(getLang("9461295"))
    self.ui.m_titleTxt:setString(getLang("52122122"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_wishBtn, getLang("52122123"))    -- 52122123=加量
    self.ui.m_wishNode:setVisible(false)

    registerScriptObserver(self, self.refreshIAP, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshView, "BuyPackgeDailyLayer_refresh")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
    self.ctl:getRefreshRandomEvent():add(self.refreshRandom,self)

    self:initParticle()
    self:initTableView()
    self:initDefaultUI()
    -- self:refreshView()
    self.ctl:reqData()
    return true
end

function BuyPackgeDailyNewView:initClickTime( )
    if not self.ctl.endTime then 
    	return 
    end
    local endTime = self.ctl.endTime
    local myUid = GlobalDataCtr.getUuid()
    cc.UserDefault:getInstance():setIntegerForKey("BuyPackgeDaily" .. myUid, endTime)
end

function BuyPackgeDailyNewView:initParticle( )
    self.ui.m_iconSpr:removeAllChildren()
    self.ui.m_particle:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particles={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}
    for k,v in pairs(particles) do
        local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
        if particle then 
            self.ui.m_particle:addChild(particle)
        end
    end
    local filePath = rootPath.."skinparticle/richangfulibaoxiang3fx4.plist"
    local particle2 = ParticleController:call("createParticleForLua", filePath)
    if particle2 then
        particle2:setScale(1.2)
        self.ui.m_iconSpr:addChild(particle2)
    end
end

function BuyPackgeDailyNewView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyNew.BuyPackgeDailyNewCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		0, "BuyPackgeDailyNewCell")
        self.ui.m_contentTable:setBounceable(false);
end

function  BuyPackgeDailyNewView:refreshView()
    self:pushUpdateTipCountMsg()
    local configData = {}
    for k, v in pairs(self.ctl.m_data.configArray ) do
        configData[k] = {
            actId = self.m_actId,
            infoData = v
        }
    end
    table.sort(configData, function (a,b)
        return atoi(a.infoData.level) < atoi(b.infoData.level)
    end)
    self:setTableViewDataSource("m_contentTable", configData)

    local isCanRandom = self.ctl.m_data.isRandom == '1'
    self.ui.m_wishNode:setVisible(isCanRandom)
    if isCanRandom then
        self.ui.m_wishBtn:setEnabled(true)
        local maxLevel = atoi(self.ctl.m_data.maxLevel) + 1
        local exchangeId = configData[maxLevel].infoData.exchangeId
        local itemData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
        if not table.isNilOrEmpty(itemData) then
            local randomItem = self.ctl.m_data.randomItem
            local exchangeReward = self.ctl.m_exchangeReward
            local p_arr = string.splitNSep( itemData.item, "|;" )
            local info, idx = table.find(p_arr, function(cur)
                return cur[1] == randomItem
            end)
            self.m_offsetIdx = idx
            local oriNum = exchangeReward and exchangeReward[randomItem] or nil
            if not oriNum then
                oriNum = info[2]
            end
            local params = {
                itemId = randomItem,
                itemNum = oriNum,
            }
            local goods_icon = utils.makeGoodsIcon(params.itemId,params.itemNum,nil,{"icon_kuang.png",
            100,1,{cc.c3b(255, 255, 255),20} })
            self.ui.m_iconNode:removeAllChildren()
            self.ui.m_iconNode:addChild(goods_icon)
            self.itemNum = tonumber(oriNum)
            self:showStaticNum()
        end
    end
end

function BuyPackgeDailyNewView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function BuyPackgeDailyNewView:onFreeBoxBtn( pSender, event )
	if utils.delayClickBtn( pSender, 1 ) or not self.ctl:isCanGetFreeRwd() then
		return
	end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctl:reqFreeGift()
end

-- 购买后刷新
function BuyPackgeDailyNewView:refreshIAP(ref)
    self.ctl:reqData()
end

function BuyPackgeDailyNewView:onEnter()
    if self.ctl:isFirstTimeEnter() then
        self:showInfoView()
    end
    self:initClickTime()
end

function BuyPackgeDailyNewView:onCleanup()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "BuyPackgeDailyLayer_refresh")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    self.ctl:getRefreshRandomEvent():remove(self.refreshRandom,self)
end

function BuyPackgeDailyNewView:update( dt )
    local nowtime = getWorldTime()
    if not self.ctl.endTime or not self.ctl.m_data then 
    	return 
    end
    local endtime = self.ctl.endTime
    local actLeftTime = format_time(endtime - nowtime)
    self.ui.m_timeActTxt:setString(getLang("4249502",actLeftTime))
    nowtime = getTimeStamp()
    local nextFreeTime = tonumber(self.ctl.m_data.nextFreeTime) / 1000
    if nextFreeTime > nowtime then
        self.ui.m_freeBoxOpen:setVisible( true )
        self.ui.m_freeBoxClosed:setVisible( false )
        self.ui.m_particle:setVisible( false )
        self.ui.m_FreeBoxBtn:setEnabled( false )
        self.ui.m_pLabelGetFree:setString(getLang("101312"))
    else
        self.ui.m_freeBoxOpen:setVisible( false )
        self.ui.m_freeBoxClosed:setVisible( true )
        self.ui.m_particle:setVisible( true )
        self.ui.m_FreeBoxBtn:setEnabled( true )
        self.ui.m_pLabelGetFree:setString(getLang("137702"))
    end
end

function BuyPackgeDailyNewView:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateBuyPackgeDaily"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function BuyPackgeDailyNewView:initDefaultUI()
    self.ui.m_lowNode:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    for index = 1, 3 do
        local plistPath = rootPath .. "skinparticle/" .. "godGift_" .. index .. ".plist"
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setContentSize(686,686)
            self.ui.m_lowNode:addChild(particle)
        end
    end
    local skin_file = rootPath .. "sk_godGift.atlas" 
    local skin_json = rootPath .. "sk_godGift_point.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        self.pointAnimationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if self.pointAnimationObj then
            local function eventCb(event) self:playExplode() end
            self.pointAnimationObj:registerSpineEventHandler(eventCb, spEventType.SP_ANIMATION_EVENT)
            self.pointAnimationObj:setAnimation(0, "zhen2", true)
            self.pointAnimationObj:setPositionX(5)
            self.ui.m_upNode:addChild(self.pointAnimationObj)
        end
    end
end

function BuyPackgeDailyNewView:showStaticNum(refresh)
    local numT = self:getAllNumTable()
    for index, num in ipairs(numT) do
        if self.ui["m_nLock" .. index] then
            self.ui["m_nLock" .. index]:setVisible(false)
        end
        if self.ui["m_nNode" .. index] then
            self.ui["m_nNode" .. index]:removeAllChildren()
            local numSp = CCLoadSprite:createSprite(string.format("giftNum%s.png", num))
            self.ui["m_nNode" .. index]:addChild(numSp)
        end
    end
    for index = 1, 5 do
        if self.ui["m_nUnlock" .. index] then
            self.ui["m_nUnlock" .. index]:setVisible(false)
        end
    end
    if refresh then
        self:runAction(utils.getDelayAction(1, function (  )
            local moveNode = self:createParticle()
            moveNode:setPosition(ccp(320, -400))
            self.ui.m_randParNode:addChild(moveNode)
            local tagetX = 50 + 70 * self.m_offsetIdx
            local tagetY = -800
            local function callback()
                self:refreshView()
                moveNode:removeFromParent()
            end
            local moveTo = cc.MoveTo:create(1, ccp(tagetX, tagetY))
            local func = cc.CallFunc:create(callback)
            moveNode:runAction(cc.Sequence:create(moveTo, func))
        end))
    end
    self.playAnimation = false
end

function BuyPackgeDailyNewView:playExplode()
    local particles = { "godGift_caihua.plist","godGift_explode.plist" }
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    for _, particle in ipairs(particles) do
        local plistPath = rootPath .. "skinparticle/" .. particle
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setContentSize(686,686)
            self.ui.m_upNode:addChild(particle)
        end
    end
    self.pointAnimationObj:setAnimation(0, "zhen2", true)
end


function BuyPackgeDailyNewView:playAni(pos)
    self.playAnimation = true
    if self.ui["m_nUnlock" .. pos] then
        self.ui["m_nUnlock" .. pos]:setVisible(true)
    end
    if self.pointAnimationObj then
        self.pointAnimationObj:setAnimation(0, "zhen1", true)
    end
    if self.ui["m_nNode" .. pos] then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_file = rootPath .. "sk_godGift.atlas" 
        local skin_json = rootPath .. "sk_godGift_num.json"
        local numT = self:getAllNumTable()
        local aniName = numT[pos]
        if cc.FileUtils:getInstance():isFileExist(skin_file) and cc.FileUtils:getInstance():isFileExist(skin_json) then
            local function completeCb(event) 
                self:showStaticNum(true)
            end
            self.numAnimationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if self.numAnimationObj then
                self.numAnimationObj:setAnimation(0, aniName, false)
                self.numAnimationObj:registerSpineEventHandler(completeCb, spEventType.SP_ANIMATION_COMPLETE)
                self.ui["m_nNode" .. pos]:removeAllChildren()
                self.ui["m_nNode" .. pos]:addChild(self.numAnimationObj)
            end
        end
    end 
end

function BuyPackgeDailyNewView:onClickWish()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_wishBtn:setEnabled(false)
    self.ctl:reqRandomData()
end

function BuyPackgeDailyNewView:getAllNumTable()
    local result = {}
    if self.itemNum and self.itemNum > 0 then
        local numStr = tostring(self.itemNum)
        local len = string.len(numStr)
        for i = len, 1, -1 do
            table.insert(result, string.sub(numStr, i, i))
        end
    end
    return result
end

function BuyPackgeDailyNewView:refreshRandom(data)
    local randomItem = data.randomItem
    local exchangeReward = self.ctl.m_exchangeReward
    self.itemNum = tonumber(exchangeReward[randomItem])
    local numT = self:getAllNumTable()
    if not table.isNilOrEmpty(numT) then
        for i = 1, #numT do
            self:playAni(i)
        end
    end
end

function BuyPackgeDailyNewView:onClickBtnInfo(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:showInfoView()
end

function BuyPackgeDailyNewView:showInfoView()
	local params = {}
    params.title = getLang("102271") --102271=详情
    if GlobalDataCtr.checkIsGreenServer() then
        params.info = getLang("52620261")
    else
        params.info = getLang("52122124")
    end
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function BuyPackgeDailyNewView:createParticle( )
    local tempNode = cc.Node:create()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particles={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}
    for k,v in pairs(particles) do
        local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
        if particle then 
            particle:setScale(0.8)
            tempNode:addChild(particle)
        end
    end
    return tempNode
end

return BuyPackgeDailyNewView