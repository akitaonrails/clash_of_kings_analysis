----------------------------
-- Author: Elex
-- Date: 2023-11-02 Thursday
-- Description: 挖宝-主界面
----------------------------
local DigTreasureActView = class("DigTreasureActView", PopupBaseView)

function DigTreasureActView:create(viewSize)
    CCLoadSprite:call("doResourceByCommonIndex", 1, true)
    CCLoadSprite:call("loadDynamicResourceByName", "DoubleDenier_digtreasure_face")
   -- CCLoadSprite:call("loadDynamicResourceByName", "Common_6")
    local view = DigTreasureActView.new()
    local winSize =GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.DigTreasure.DigTreasureActView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode1")

    --Drequire("game.activity.DigTreasure.DigTreasureActView_ui"):create(view, 1, viewSize)
    if view:initView() then return view end
end
function DigTreasureActView:ctor()
    self.ctrl = require("game.activity.DigTreasure.DigTreasureController").getInstance()
end
function DigTreasureActView:onEnter()
    registerScriptObserver(self, self.updateView, "TreasureDigging.Data")
    registerScriptObserver(self, self.digTreasureCallBack, "DIG_TREASURE_CALLBACK")
    registerScriptObserver(self, self.digTreasureAniCallBack, "DIG_TREASURE_ANI_CALLBACK")
    registerScriptObserver(self,self.updateBottomBtns,PAYMENT_COMMAND_RETURN)
end
function DigTreasureActView:onExit()
    unregisterScriptObserver(self, "TreasureDigging.Data")
    unregisterScriptObserver(self, "DIG_TREASURE_CALLBACK")
    unregisterScriptObserver(self, "DIG_TREASURE_ANI_CALLBACK")
    unregisterScriptObserver(self,PAYMENT_COMMAND_RETURN)
end
function DigTreasureActView:initView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self:initGroupView()
    self.m_digTimesLimt = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57710", "dig_times") 
    if not self.m_digTimesLimt then -- 挖宝次数
        self.m_digTimesLimt = 0
    end
    self.ctrl.m_canDigTreasure = true
    self.CellTbl = {}
    self.m_currentBigIndex = -1  -- 当前挖宝的索引

    local height =  self.ui.m_listNode:getPositionY() - 110;
    self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,height))
    local size =self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_listNode:addChild(self.m_tableView)
    
    self.ui.m_bubbleDes:setColor(cc.c3b(188, 188, 188))
    self.ui.m_lbDes:setColor(cc.c3b(150,137,109))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_luckyGuyBtn, getLang("681004"))
    self.ui.m_pSpriteBeauty:setVisible(false)
    self.ui.m_pSprite106:setVisible(false)
    self.ctrl:reqData()
    self:showSpine()
    self.ui.m_titleTxt:setString(getLang("52666701"))       -- 美女挖宝
    self.ui.m_lbBigReward:setString(getLang("52676906")) 
    self.ui.txt_check:setString(getLang("52666703"))        -- 连挖一行
    self.ui.m_rewardLabel:setString(getLang("52666704"))    -- 奖励预览
    self.ui.m_lbBigReward:setColor(cc.c3b(251,235,187))
    self.ui.txt_check:setColor(cc.c3b(251,235,187))
    self.ui.m_skipLale:setColor(cc.c3b(251,235,187))
    self.ui.m_rewardLabel:setColor(cc.c3b(251,235,187))
    self.ui.m_freeLabel:setString(getLang("103672"))
    
   
    return true
end

function DigTreasureActView:sortGridByIndex()
    local function sort(data1, data2)
        return atoi(data1.index) < atoi(data2.index)
    end
    table.sort(self.ctrl.m_grid, sort)
end

-- 美女动画
function DigTreasureActView:showSpine( )
    -- 背景动画
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    local json = dpath .. "background.json"
    local atlas = dpath .. "sk_background.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		local spine = IFSkeletonAnimation:call("create", json, atlas)
		MyPrint("animationObj added is ok ani_name  ","background")
		self.ui.m_backgroundSpneNode:addChild(spine,65535)
        spine:setAnimation(0, "daiji", true)
		spine:setPosition(ccp(0,0))
    else
        self.ui.m_pSprite106:setVisible(true)
	end
    -- 美女动画
    local json = dpath .. "beauty.json"
    local atlas = dpath .. "sk_beauty.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		MyPrint("animationObj added is ok ani_name  ","beauty")
		self.ui.m_beautySpneNode:addChild(self.animationObj,65535)
        self.animationObj:setAnimation(0, "daiji", true)
		self.animationObj:setPosition(ccp(0,-7))
		self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
    else
        self.ui.m_pSpriteBeauty:setVisible(true)
    end

    local json = dpath .. "axehead.json"
    local atlas = dpath .. "sk_axehead.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_axHeadAnimation = IFSkeletonAnimation:call("create", json, atlas)
		MyPrint("animationObj added is ok ani_name  ","axehead")
		self.ui.m_rootNode:addChild(self.m_axHeadAnimation,65535)
		self.m_axHeadAnimation:setPosition(ccp(-100,-100))
    end
end

-- spine动画回调
function DigTreasureActView:spineEventHandler(event)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		MyPrint("spineEventHandler called，=" ,ani_name)
		if ani_name == "wakuang" then 	                    
            self:playBigTreasureAct()
        elseif ani_name == "kaige" then
            if not table.isNilOrEmpty(self.ctrl.m_extrasExtraGrid) then
                self:playExtraExtraAct()
                self.ctrl.m_extrasExtraGrid = {}
                return
            end
            if self.ctrl.m_bigRewardIndex ~= "-1" then         
                self:playBigAct()   
            else
                --self.ctrl.m_canDigTreasure = true     
                self.animationObj:setAnimation(0, "daiji", true)
            end 
            if not table.isNilOrEmpty(self.ctrl.m_extrasGrid ) then
                self:rewardAct()
            end
        elseif ani_name == "feiwen" then 
            self.animationObj:setAnimation(0, "wink", false)     
                          
            --CCCommonUtilsForLua:call("flyHint", "", "", getLang("52666712"),3,-888)
        elseif ani_name == "wink" then
            --self.ctrl.m_canDigTreasure = true
            self.animationObj:setAnimation(0, "daiji", true)    
		end
        if ani_name ~= "daiji" then
        end      
	elseif  event ~= nil and event.type == "event" then
		if event.eventData.name == "hit" then
			self:shakeAndClearScreen()
		end
	end
end

-- 大奖动画
function DigTreasureActView:playBigAct()
    if self.animationObj then
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0,"feiwen",false)
    end               
    self.m_currentBigIndex = -1
end

-- 点击挖宝格子返回
function DigTreasureActView:digTreasureAniCallBack(pObj)
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.m_costItemId))
    local itemCount = 0
    if toolInfo then
        itemCount = toolInfo:call("getCNT")
    end
    -- 一行有5个格子
    local rowNum = 5 
    --可以挖的格子数量
    local canDigCount = 1
    if pObj then
        local cInt = tolua.cast(pObj, "CCInteger")
        if cInt then
            local cellIndex = cInt:getValue()  
            local row = math.floor(cellIndex / rowNum)
            local index = (row + 1) * rowNum     
            if self.ui.m_selectSpr:isVisible() then
                for i = index - rowNum + 1,index do
                    if self.ctrl.m_grid[i].isDig == "0" then
                        canDigCount = canDigCount + 1
                    end
                end  
                canDigCount = canDigCount - 1           
            end
            -- 需要消耗道具的数量
            local needCostItemNum = canDigCount * atoi(self.ctrl.m_costItemNum) * self.m_multiple - atoi(self.ctrl.m_freeNum)
            if itemCount < needCostItemNum then 
                local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
                PopupViewController:call("addPopupView", ItemGetMethodView:create(self.ctrl.m_costItemId))
                return
            end
            self.ui.m_pDialog:setVisible(false)
            self.m_currentBigIndex = cellIndex + 1
            -- 播放动画的情况需要 播放完 才能再次点击
            if not self.ui.m_skipSelect:isVisible() then 
                self:digAction(cellIndex)
            end
            self.ctrl.m_canDigTreasure = false 
            local type = self.ui.m_selectSpr:isVisible() and 1 or 0          
            self.ctrl:treasureDiggingDig(type,cellIndex,self.m_multiple)     
        end
    end  
end

-- 挖宝返回
function DigTreasureActView:digTreasureCallBack(pObj)
    if pObj then
        if self.ui.m_skipSelect:isVisible() then
            self:rewardAct()
            self:updateView()
            if self.ctrl.m_bigRewardIndex ~= "-1" then
                -- 播放完奖励 再请求新数据
                -- runTimeDelayFunc(self, function()            
                --     self.ctrl:reqData()    
                --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("52666712"),3,-888)
                -- end, 1.5) 
            end
        else
            -- 挖宝的动画 
            for key, value in pairs(self.ctrl.m_digGrids) do
                local index = value + 1   
                local cell =  self.CellTbl[index]                       
                cell:playDigAnimation()               
            end     
            if self.animationObj then
                self.animationObj:setAnimation(0,"wakuang",false)     
            end  
            local digActTime = 2 -- 格子挖宝播放动画大概需要的时间  
            if table.isNilOrEmpty(self.ctrl.m_extrasGrid ) then
                runTimeDelayFunc(self, function()  
                    self:rewardAct()
                end, digActTime + self.m_multipleTime)
            end  
            local delayTime = self.ctrl.m_bigRewardIndex == "-1" and 1 or 3 
            runTimeDelayFunc(self, function()            
                self:updateView()
                -- 额外的格子 播完动画再显示
                for key, v in pairs(self.ctrl.m_extrasGrid) do
                    local cell =  self.CellTbl[v.index+1]
                    cell:setNormalSpVisible(true)
                end 
                for key, v in pairs(self.ctrl.m_extrasExtraGrid) do
                    local cell =  self.CellTbl[v.index+1]
                    cell:setNormalSpVisible(true)
                end 
            end, 1) 
        end    
    end
end
-- 额外道具的额外道具
function DigTreasureActView:playExtraExtraAct()
    if not table.isNilOrEmpty(self.ctrl.m_extrasExtraGrid ) then
        self.animationObj:setAnimation(0,"kaige",false)
        for key, v in pairs(self.ctrl.m_extrasExtraGrid) do
            self:unLockGridAct(v.index+1)    
        end 
    end	
end

function DigTreasureActView:playBigTreasureAct() 
    -- 播放 额外开格动画
    if not table.isNilOrEmpty(self.ctrl.m_extrasGrid ) then
        self.animationObj:setAnimation(0,"kaige",false)
        for key, v in pairs(self.ctrl.m_extrasGrid) do
            self:unLockGridAct(v.index+1)     
            -- 特殊道具的特效 
            if v.rewardItemId == self.ctrl.m_moreGridItemId then
                local cell =  self.CellTbl[v.index+1]
                runTimeDelayFunc(self, function()            
                    cell:addParticle()
                end, 1.7)   
            end
                
        end 
    end	
    -- 大奖动画
    if  self.ctrl.m_bigRewardIndex ~= "-1" then  
        self.ui.m_bubbleDes:setString(getLang("52666705")) 
        -- 额外道具为空    
        if table.isNilOrEmpty(self.ctrl.m_extrasGrid) then              
            self:playBigAct()
        end        
    else
        self.ui.m_bubbleDes:setString(getLang("52666706"))   
        self.m_currentBigIndex = -1
        if table.isNilOrEmpty(self.ctrl.m_extrasGrid ) then
            self.animationObj:setAnimation(0, "daiji", true)
            --self.ctrl.m_canDigTreasure = true
        end
    end  
    self.ui.m_pDialog:setVisible(true)
    runTimeDelayFunc(self, function()            
        self.ui.m_pDialog:setVisible(false)
    end, 2)  
end

-- 挖格子斧头动画
function DigTreasureActView:digAction(index)
    local cell =  self.CellTbl[index+1]
    local a = cell:convertToWorldSpace(cc.p(0,0))
    local c = self.ui.m_rootNode:convertToNodeSpace(a)
    if self.m_axHeadAnimation then
        self.m_axHeadAnimation:setAnimation(0, "ft", false)
        self.m_axHeadAnimation:setPosition(cc.p(c.x+cell:getContentSize().width/2,c.y+15))
    end 
end

-- 解锁更多格子动画
function DigTreasureActView:unLockGridAct(index)
    local cell =  self.CellTbl[index]
    local a = cell:convertToWorldSpace(cc.p(0,0))
    local c = self.ui.m_rootNode:convertToNodeSpace(a)

    runTimeDelayFunc(self, function()            
        cell:playDigAnimation1()
    end, 1.5)  

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"
    local pos = cc.p(self.ui.m_pNodeFly:getPositionX(),self.ui.m_pNodeFly:getPositionY())
    local particle = ParticleController:call("createParticleForLua", rootPath.."wabao_tuoweilizi.plist")
    if particle then 
        particle:setContentSize(cc.size(9999, 9999))
        self.ui.m_rootNode:addChild(particle)
        particle:setPosition(pos)
    end

    local moveto = cc.MoveTo:create(1, cc.p(c.x+cell:getContentSize().width/2,c.y+cell:getContentSize().height/2))
    local callFunc = cc.CallFunc:create(function ( ... )
        particle:removeFromParentAndCleanup()
    end)
    local sequence = cc.Sequence:create(moveto,callFunc)
    particle:runAction(sequence)
end

function DigTreasureActView:rewardAct()
    local delTime = 1
    if self.m_multiple > 1 then
        if not table.isNilOrEmpty(self.ctrl.m_extrasExtraGrid ) then
            delTime = 3
        elseif not table.isNilOrEmpty(self.ctrl.m_extrasGrid ) then
            delTime = 2
        end
    end
    if self.ctrl.m_isSkipAct then
        delTime = 1.5
    end
    runTimeDelayFunc(self, function()            
        self.ctrl:rewardAct() 
    end, delTime)  
     -- 播放完奖励 再请求新数据
    runTimeDelayFunc(self, function()   
        if self.ctrl.m_bigRewardIndex ~= "-1" then
            self.ctrl:reqData() 
        end         
        self.ctrl.m_canDigTreasure = true    
    end, delTime + 0.5)  
end
-- 刷新界面
function DigTreasureActView:updateView()
    self:sortGridByIndex()
    --刷新格子
    if table.isNilOrEmpty(self.CellTbl) then
        self.m_tableView:reloadData()
    else
        for key, v in pairs(self.ctrl.m_grid) do
            local cell =  self.CellTbl[v.index+1]
            cell:refreshCell(v)
        end  
    end
    -- 剩余格子数量
    self.ui.m_lbDes:setString(getLang("52666711", self.ctrl.m_remainGridNum))
    -- 大奖专属道具
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.m_bigRewardItemId))
    if toolInfo then
        self.ui.m_bigReward:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_bigReward, 70, true)
        self.ui.m_itemBig:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
    end 
    --self.ui.m_digTimes:setString(self.ctrl.m_digNum)
    self.ui.m_bigTimes:setString(self.ctrl.m_bigNum)
    --self.ui.m_bigTimes:enableOutline(cc.c4b(255, 255, 255, 255),1)

    self.m_underline = CCLoadSprite:call("createScale9Sprite","line_white.png")
    self.m_underline:setContentSize(CCSize(self.ui.m_bigTimes:getContentSize().width, 1))
    self.m_underline:setPosition(cc.p(0,0))
    self.m_underline:setAnchorPoint(cc.p(0,0.5))
    self.ui.m_bigTimes:addChild( self.m_underline)

    -- 消耗道具数量
    self:updateBottomBtns()
    self.ui.m_bigRewardNum:setString(self.ctrl.m_bigRewardItemNumLowerLimit.." - "..self.ctrl.m_bigRewardItemNumUpperLimit)
    -- 显示跳过动画
    self.ui.m_checkAni:setVisible(tonumber(self.ctrl.m_digNum) >= tonumber(self.m_digTimesLimt))
end

-- 刷新消耗道具状态
function DigTreasureActView:updateBottomBtns()
    self:refreshCount()
    if atoi(self.ctrl.m_freeNum) == 0 then
        self.ui.m_ResLabel:setVisible(true)
        self.ui.m_toolSp:setVisible(true)
        self.ui.m_freeLabel:setVisible(false)
        self.ui.m_PlusNode:setVisible(true)
    else
        self.ui.m_ResLabel:setVisible(false)
        self.ui.m_toolSp:setVisible(false)
        self.ui.m_freeLabel:setVisible(true)
        self.ui.m_PlusNode:setVisible(false)
    end
end

function DigTreasureActView:refreshCount()
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.m_costItemId))
    local count = 0
    if toolInfo then
        count =  toolInfo:call("getCNT")
        self.ui.m_toolSp:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
        --self.ui.m_itemIcon:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
    end
    self.ui.m_ResLabel:setString(count.."/"..(atoi(self.ctrl.m_costItemNum) * self.m_multiple))
end
-- 初始化轮组 组建
function DigTreasureActView:initGroupView()
	local params = {}
    params.arr = {}
    self.m_groupId = 1
	local choseIndex = 0
    self.m_roundView = nil
    self.m_multiple = 1
    self.m_multipleTime = 0
    local multiple = {"1","5","10"}
	for index = 1 ,#multiple do 
        local value = {}
        value.valueKey = index 
        value.valueString =  multiple[index]
        params.arr[#params.arr + 1] =  value
        if self.m_groupId == index then 
            choseIndex = index
        end 
    end

    params.choseIndex =  choseIndex
    params.changeEventKey = "dig_treasure_multiple_update"
	if self.m_roundView == nil then
		self.m_roundView = Drequire("game.activity.DigTreasure.DigTreasureMulList"):create(params)
		self.ui.m_mulNode:addChild(self.m_roundView)
	
		self.m_roundView:setChangeSelectFunc(function(config)
			  self.m_groupId = config.valueKey
              self.m_multiple = tonumber(config.valueString)
              self.m_multipleTime = tonumber(config.valueString) > 1 and 1.5 or 0
			  self:updateMultiple()
		end )
	end
end

function DigTreasureActView:updateMultiple()
    self:refreshCount()
end

function DigTreasureActView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.ctrl.m_grid then return end
    local  cell = Drequire("game.activity.DigTreasure.DigTreasureActCell"):create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.ctrl.m_grid[luaIdx])
        self.CellTbl[luaIdx] = cell
    end
	return cell
end

function DigTreasureActView:numberOfCellsInTableView()
    return math.ceil(#self.ctrl.m_grid / 5)
end

function DigTreasureActView:numberOfGridsInCell()
    return 5
end

function DigTreasureActView:gridSizeForTable()
    return 120, 120
end

-- 跳过动画
function DigTreasureActView:onSkipBtnClick()
    self.ui.m_skipSelect:setVisible(not self.ui.m_skipSelect:isVisible())
    self.ctrl.m_isSkipAct = self.ui.m_skipSelect:isVisible()
    if self.ui.m_skipSelect:isVisible() == false then
        -- 打点
        LogController:postEventLog("DIG_JUMP_OVER_ACTION", {uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    end
end
-- 连挖一行
function DigTreasureActView:onSwitchBtnClick()
    self.ui.m_selectSpr:setVisible(not self.ui.m_selectSpr:isVisible())
    if self.ui.m_selectSpr:isVisible() == true then
        -- 打点
        LogController:postEventLog("DIG_DIG_ONE_LINE", {uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    end
end

-- 加道具资源
function DigTreasureActView:onAddResBtnClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.ctrl.m_costItemId))
end

-- 奖励预览
function DigTreasureActView:onRewardPreviewClick()
    local view = Drequire("game.activity.DigTreasure.DigTreasureRewardView"):create()
	PopupViewController:addPopupView(view)
end
-- 帮助
function DigTreasureActView:onClickHelp()
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52666709")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end
-- 挖奖记录
function DigTreasureActView:onRecodClick()
    local view = Drequire("game.activity.DigTreasure.DigTreasureRecordView"):create()
    PopupViewController:addPopupView(view)
end

return DigTreasureActView