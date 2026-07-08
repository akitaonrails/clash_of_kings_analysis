local VipDukeMgrInst = require("game.Vip.VipDukeMgr").getInstance()

local VipDetailView = class("VipDetailView",
    function()
        return PopupBaseView:create()
    end
)
VipDetailView.__index = VipDetailView

function VipDetailView:create()
    local tViewClass = VipDukeMgrInst:isDukeSystemOpen() and Drequire("game.Vip.VipDetailHasDukeView") or VipDetailView
    -- local tViewClass = VipDukeMgrInst:isDukeSystemOpen() and VipDetailView or VipDetailView
	local view =  tViewClass.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function VipDetailView:getCCBI(  )
    return "ccbi/Lua_VipDetailView.ccbi"
end

function VipDetailView:initView()
    if FunOpenController:isUnlock("fun_vip", true) == false then
        return false
    end
    if self:init(true, 0) == false then
		-- dump("VipDetailView init error")
    	return false	
	end

	self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    -- 101,和105是为了界面icon显示的
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 105, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = self:getCCBI()
  	local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
	if ccbNode == nil then
		dump("VipDetailView loadccb error")
		return false
	end
    self.ccbNode = ccbNode
    
	local realSize = getWinSize()
	self:setContentSize(realSize)
  	self:addChild(ccbNode)
	if self.m_bIsPad then
  		ccbNode:setScale(2.4)
  	else
  		local extH = self:call("getExtendHeight")
  		ccbNode:setPositionY(extH)
        
        -- addWrapSprite(self.m_wallListNode, "BG_danse07.png", extH)
  		local size = self.m_listNode:getContentSize()
  		self.m_listNode:setContentSize(CCSize(size.width, size.height + extH))

  		self.m_downPageNode:setPositionY(self.m_downPageNode:getPositionY() - extH)
        local bgSprSize = self.m_downBgSpr:getContentSize()
        self.m_downBgSpr:setContentSize(cc.size(bgSprSize.width,bgSprSize.height+extH))
        self.m_decNode:setPositionY(self.m_decNode:getPositionY() - extH)
  	end

  	-- self:registerTouchFuncs()
    function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.m_touchLayer:setSwallowsTouches(false)
    -- self.m_touchLayer:set

    self.vipStoreState = CCCommonUtilsForLua:isFunOpenByKey("svip_shop")
    dump(" self.vipStoreState is: "..tostring(self.vipStoreState))
  	registerNodeEventHandler(self)

    return true
end

function VipDetailView:onEnter()
    cclog("onEnter here....")
    -- body    
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:setViewByType()
end

function VipDetailView:onExit()
    -- body
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

function VipDetailView:update()
	self:onTimer()
end

function VipDetailView:onTouchBegan(x, y)
    if not self.m_midNode:isVisible(  ) then
        return false
    end
    dump(" VipDetailView:onTouchBegan ~~~~~~~~~~~~")
    self.touchType = 0
    self.touch_x = x
    self.touch_y = y
    self.isMoving = -1   -- -1未开始，0开始滑动，1横向，2纵向
    for index, spr in pairs(self.m_lvBgSpr) do
        -- 1 - 10 点击上方的vip按
        if touchInside(spr, x, y) then
            self.touchType = index
            return true
        end
    end

    if touchInside(self.m_listNode, x, y) then
        self.touchType = 100
        self.isMoving = 0
        return true
    end

    return false
end

function VipDetailView:onTouchMoved(x, y)
    dump(" VipDetailView:onTouchMoved ~~~~~~~~~~~~")
    if self.touchType == 100 then
        if self.isMoving == 0 and ccpSquareDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 200 then
            -- 有滑动了，
            local offX = math.abs(self.touch_x - x)
            local offY = math.abs(self.touch_y - y)
            if offX > offY then
                self.isMoving = 1
                -- 开始左右滑动，通知tableView,并禁用table上的scrollview
                -- self.m_tableViewList:onTouchBegan(self.touch_x, self.touch_y)
                -- self.m_tableViewList:onTouchMoved(x, y)
                self.m_curCell:setScrollViewEnabled(false)
            else
                self.isMoving = 2
                self.m_tableViewList:setTableTouchEnabled(false)
            end
        elseif self.isMoving == 1 then
            -- 左右滑动
            -- self.m_tableViewList:onTouchMoved(x, y)
        elseif self.isMoving == 2 then
        end
    end
end

function VipDetailView:onTouchEnded(x, y)
    dump(" VipDetailView:onTouchEnded ~~~~~~~~~~~~")
    if self.touchType >= 1 and self.touchType <= 10 then
        if (touchInside(self.m_lvBgSpr[self.touchType], x, y)) then
            local touchIndex = self.touchType
            if self.vipType == 2 then
                touchIndex = 10 + self.touchType
            end
            self:moveCellToIndex(touchIndex)
        end
    end

    if self.touchType == 100 then
        if self.isMoving == 1 then
            self.m_curCell:setScrollViewEnabled(true)
            -- self.m_tableViewList:onTouchEnded(x, y)
        else
            self.m_tableViewList:setTableTouchEnabled(true)
        end
    end
end

function VipDetailView:isSvip(  )
    return self.m_vipType == 2
end

function VipDetailView:getTitleName( isSvip )
    return isSvip and getLang( "103075" ) or getLang( "103000" )
end

function VipDetailView:setViewByType()
    self.m_scrollChangeType = 0

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	self.SVIPLevel = playerInfo:getProperty("SVIPLevel")
	self.vipPoints = playerInfo:getProperty("vipPoints")
	self.sVipPoints = playerInfo:getProperty("SVIPPoint")
	self.vipLevel = VipUtil:call("getVipLevel", self.vipPoints)
	local vipType = 1
	if self.SVIPLevel > 0 then
		vipType = 2
        self:setTitleName(self:getTitleName(true));    -- 103075=SVIP
    else
        self:setTitleName(self:getTitleName(false));    -- 103000=VIP
	end
    self.m_vipType = vipType

	self.m_leftBtnTxt:setString(getLang("138054"))   -- 138054=获得积分
	self.m_rightBtnTxt:setString(getLang("101097"))  -- 101097=点击激活
	local currLvPoint = 0
	local nextLvPoint = 0
    local levelCount = 10
    local m_curVipIndex,realLevel
	if vipType == 1 then  -- vip
        self.m_svipMidNode:setVisible(false)
        self.m_vipMidNode:setVisible(true)
        self.m_vipLevelTxt:setString(getLang("103001", self.vipLevel))  --103001=VIP{0}
        if VipUtil:call("isSVIP") then
            self.m_upDesTxt:setString(getLang("103117"))  -- 103117=升级SVIP可获得全部VIP和更多权限
        else
            if playerInfo:getProperty("vipEndTime") - getWorldTime() > 0 then
                self.m_upDesTxt:setString(getLang("103004"))--1103004=VIP激活中
            end
        end

        local nextDayLoginVipReward = playerInfo:getProperty("nextDayLoginVipReward")
        self.m_midDesTxt:setString(getLang("103045", nextDayLoginVipReward))  -- 103045=今日已获赠{0}VIP点
        self.m_downLevelTxt:setString(getLang("103001", self.vipLevel)) -- 103001=VIP{0}
        -- 点数
        currLvPoint = self.vipPoints
        nextLvPoint = tonumber(CCCommonUtilsForLua:getPropById(tostring(self.vipLevel+7000), "point"))
        realLevel = self.vipLevel
        m_curVipIndex = self.vipLevel
    elseif vipType == 2 then -- svip
        self.m_svipMidNode:setVisible(true)
        self.m_svipLevelTxt:setString(getLang("103076", self.SVIPLevel)) -- 103076=SVIP{0}
        self.m_vipMidNode:setVisible(false);
        -- cclog("do set ownnnnnn")
        self.m_upDesTxt:setString(getLang("103118", self.SVIPLevel))  -- 103118=您现在拥有SVIP{0}级和全部VIP特权
        self.m_midDesTxt:setString(getLang("103099"))  -- 103099=SVIP点可通过购买、日常奖励或参加活动获得
        self.m_downLevelTxt:setString(getLang("103076", self.SVIPLevel))  -- 103076=SVIP{0}
        
        levelCount = VipUtil:call("getSvipShowLevel")
        local safeLevel = self.SVIPLevel>levelCount and levelCount or self.SVIPLevel
        currLvPoint = self.sVipPoints
        nextLvPoint = tonumber(CCCommonUtilsForLua:getPropById(tostring(safeLevel+7010), "spoint"))
        realLevel = self.SVIPLevel
        m_curVipIndex = 10+self.SVIPLevel
        levelCount = levelCount + 1
    end
    self.m_curVipIndex = m_curVipIndex
    self.vipIndex = m_curVipIndex
    self.vipType = vipType
    nextLvPoint = nil == nextLvPoint and VipUtil:call("getVip10Point") or nextLvPoint
    self.m_pointTxt:setString(currLvPoint.."/"..nextLvPoint)
    if nextLvPoint ~=0 and nextLvPoint >= currLvPoint then
        self.m_barSpr:setScaleX(currLvPoint/nextLvPoint)
    end
    -- 设置中间的vip级别
    local levelListSize = self.m_levelListNode:getContentSize()
    
	if self.m_midScroll then
    	self.m_midScroll:removeFromParent()
    	self.m_midScroll = nil    
    end
    self.m_midScroll = CCScrollView:create(levelListSize)
    self.m_midScroll:setDirection(kCCScrollViewDirectionHorizontal)
    self.m_levelListNode:addChild(self.m_midScroll)

    local m_midScroll = self.m_midScroll

    local halfLevelBg = CCLoadSprite:call("createSprite", "BG_yingxiongpinzhikuang_cheng.png"):getContentSize().width / 2
    local dx = (levelListSize.width - (halfLevelBg*2))/9-1
    local h = levelListSize.height
    self.up_select_spr_dx = dx

    -- vip等级级别列表
	local progressBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban03.png")
	progressBg:setPreferredSize(cc.size(dx*(levelCount-1), 22))
	progressBg:setPosition(halfLevelBg,(h/2)-14)
    m_midScroll:addChild(progressBg)

	local progressBar = CCLoadSprite:call("createScale9Sprite", "PRO_huangse.png")
	progressBar:setPreferredSize(cc.size(dx*(realLevel-1), 46))
	progressBar:setPosition(halfLevelBg, h/2 - 11)
	progressBar:setScaleY(0.38)
    m_midScroll:addChild(progressBar)

    -- 各个vipNode节点
    local m_lvBgSpr = {}
    local m_lvBgNode = {}
    for i = 1, levelCount do 
    	local lvNode = cc.Node:create()
    	local sprName = "BG_yingxiongpinzhikuang_bai.png"
    	if realLevel >= i and self.SVIPLevel > 0 then
    		sprName = "BG_yingxiongpinzhikuang_cheng.png"
    	end
    	m_lvBgSpr[i] = CCLoadSprite:createSprite(sprName)
        m_lvBgSpr[i]:setScale(0.5)
    	lvNode:addChild(m_lvBgSpr[i])
    	local lvTxt = cc.Label:createWithSystemFont(tostring(i), "Helvetica", 22, cc.size(0.0,0))
    	if realLevel < i then
    		lvTxt:setColor(cc.c3b(147,147,147))
    	else
    		lvTxt:setColor(cc.c3b(236,220,170))
    	end
    	lvNode:addChild(lvTxt)
    	lvNode:setPosition(cc.p(halfLevelBg + (i - 1)*dx, h/2))
    	m_midScroll:addChild(lvNode)
        m_lvBgNode[i] = lvNode
    end

    self.m_lvBgSpr = m_lvBgSpr
    self.m_lvBgNode = m_lvBgNode

    -- 各vip节点上的选中光圈
    local selectIdx = realLevel
    local selectSpr = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_xuanzhong.png")
    local selectSize = selectSpr:getContentSize()
    -- selectSpr:setPosition(cc.p(0, h/2 - selectSize.height/4))

    selectSpr:setScale(0.5)
    m_midScroll:addChild(selectSpr)
    self.selectSpr = selectSpr

    -- 设定偏移及华东
    if levelCount<=10 then
        m_midScroll:setTouchEnabled(false)
    elseif vipType == 2 and self.SVIPLevel>6 then
        if self.SVIPLevel<10 then
            m_midScroll:setContentOffset(cc.p(levelListSize.width/2-spx, 0))
        else
            m_midScroll:setContentOffset(cc.p(-levelListSize.width/2-15, 0))
        end
    end

    -- 左侧node
    local leftLvStr = ""
    local leftSprName = "BG_yingxiongpinzhikuang_bai.png"
    if self.SVIPLevel>0 then
        leftSprName = "BG_yingxiongpinzhikuang_cheng.png"
        local safeLevel = self.SVIPLevel>levelCount and levelCount or self.SVIPLevel
        leftLvStr = tostring(safeLevel)
    else
        leftLvStr = tostring(self.vipLevel)
    end
    local leftBgSpr = CCLoadSprite:createSprite(leftSprName)
    leftBgSpr:setScale(0.5)
    self.m_leftLvNode:addChild(leftBgSpr)
    local leftLvTxt = cc.Label:createWithSystemFont(leftLvStr, "Helvetica", 22, cc.size(0.0,0))
    leftLvTxt:setColor(cc.c3b(236,220,170))
    self.m_leftLvNode:addChild(leftLvTxt)
    
    -- 右侧node
    local rightLvStr = ""
    local rightSprName = "BG_yingxiongpinzhikuang_bai.png"
    if self.SVIPLevel>0 then
        if currLvPoint>=nextLvPoint then
            rightSprName = "BG_yingxiongpinzhikuang_cheng.png"
        end
        local safeLevel = self.SVIPLevel>levelCount and levelCount or self.SVIPLevel
        rightLvStr = tostring(safeLevel+1)
    elseif self.SVIPLevel==0 and self.vipLevel ==10  then
        rightLvStr = GlobalDataCtr.checkIsGreenServer() and "10" or "1"
    else
        rightLvStr = tostring(self.vipLevel +1)
    end

    local rightBgSpr = CCLoadSprite:createSprite(rightSprName)
    rightBgSpr:setScale(0.5)
    self.m_rightLvNode:addChild(rightBgSpr)
    local rightLvTxt = cc.Label:createWithSystemFont(rightLvStr, "Helvetica", 22, cc.size(0.0,0))
    if currLvPoint >= nextLvPoint then
        rightLvTxt:setColor(cc.c3b(236,220,170))
    else
        rightLvTxt:setColor(cc.c3b(147,147,147))
    end
    self.m_rightLvNode:addChild(rightLvTxt)

    self:addDownScrollToNode()
    self:onTimer()
end

function VipDetailView:onTimer()
    -- cclog("onTimer,,,,")
    --怀旧服上vip永久生效
    if GlobalDataCtr.checkIsGreenServer() then
        self.m_stateTxt:setVisible(false)
        self.m_timeTxt:setVisible(false)
        self.m_upDesTxt:setPositionY(0)
        self.m_rightBtnNode:setVisible(false)
        self.m_leftBtnNode:setPositionX(0)
        if self.m_entryId then
            self:getScheduler():unscheduleScriptEntry(self.m_entryId)
            self.m_entryId = nil 
        end
    end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local vipEndTime = playerInfo:getProperty("vipEndTime")    
	local dtime = vipEndTime - getWorldTime()
    if dtime<0 then
        if self.m_entryId then
            self:getScheduler():unscheduleScriptEntry(self.m_entryId)
            self.m_entryId = nil
        end
        self.m_stateTxt:setString(getLang("103011"))  -- 103011=（未激活）
        self.m_timeTxt:setString("")
    else
        self.m_stateTxt:setString("")
        self.m_timeTxt:setPositionX(self.m_stateTxt:getPositionX()+self.m_stateTxt:getContentSize().width+10)
        self.m_timeTxt:setString(format_time(dtime))
    end    
end

function VipDetailView:setDownPageNode()
    local px = 0;
    local index = self.m_curVipIndex
    local beShowSign = false
    local vip_name = 'default'
    if self.m_curVipIndex <= 10 then
        px = self.m_curVipIndex*30 - 240
        self.m_pageFlag:setPositionX(px)
        vip_name = getLang("103001", self.m_curVipIndex)
        self.m_downLevelTxt:setString(vip_name)  -- 103001=VIP{0}
        if self.vipType == 1 then
            beShowSign = true
        end
    elseif self.m_curVipIndex > 10 and self.m_curVipIndex <= 25 then
        local levelCount = VipUtil:call("getSvipShowLevel")
        if levelCount > 10 then
            self.m_downPageNode:setPositionX(0)
            self.m_hidePageNode:setVisible(true)
        end
        px = (self.m_curVipIndex-10)*30 - 240
        vip_name = getLang("103076", self.m_curVipIndex-10)
        self.m_downLevelTxt:setString(vip_name) -- 103076=SVIP{0}
        index = self.m_curVipIndex-10
        if self.vipType == 2 then
            beShowSign = true
        end
    end
    self.m_pageFlag:setPositionX(px)

    self:setPrivateTitle(vip_name)
    
    if self.selectSpr then
        self.selectSpr:setVisible(beShowSign)
        if beShowSign then
            self.selectSpr:setPositionX(self.m_lvBgNode[index]:getPositionX() - self.selectSpr:getContentSize().width/4)
        end
    end
end

function VipDetailView:setPrivateTitle( vip_name )
    
end
------------------------------------------------------ 滚动页面 Start ------------------------------------------------------
local vipPageCell = class("vipPageCell", function()
    return CCTableViewCell:new()
end)

VipDetailView.class_vipPageCell = vipPageCell

local cellHeight = 110
function vipPageCell:create(param)
    --初始化界面
    self.viewSize = param.viewSize
    self:setContentSize(self.viewSize)
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.viewSize)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    self:addChild(scrollView)
    scrollNode = cc.Node:create()
    scrollView:setContainer(scrollNode)
    self.m_scrollView = scrollView
    self.m_container = scrollNode
    self.vipStoreState = CCCommonUtilsForLua:isFunOpenByKey("svip_shop")
    self:refresh(param)
    return self
end

function vipPageCell:refresh(param)
    self.vipIndex = param.index
    self.m_container:removeAllChildren()

    local itemID = tostring(7000+self.vipIndex - 1)
    local displayId = "7090"
    if self.vipIndex > 10 then
        displayId = "7099"
    end
    local XMLDisplay = CCCommonUtilsForLua:getPropById(displayId, "display")
    local tbl = string.split(XMLDisplay, "|")
    -- dump(tbl, "vipPageCell XMLDisplay is: ")
    local vipCell = require("game.Vip.VipDetailCell")
    -- local vipCell = require("game.Vip.VipDetailCell")

    local baseNode = cc.Node:create()
    local xn = 0
    local yn = 1
    local height = 0
    --新服攻打玩家收益限制开关
    local resource_plunder_limit = CCCommonUtilsForLua:call("isFunOpenByKey", "resource_plunder_limit")
    if (not resource_plunder_limit) then
        local t = {}
        for i, key in pairs(tbl) do
            if key == "wood_limit" or key == "food_limit" or key == "iron_limit" or key == "silver_limit" then
                
            else
                t[#t + 1] = key
            end
        end
        tbl = t
    end
    
    for i, key in pairs(tbl) do
        local vipValStr = CCCommonUtilsForLua:getPropById(itemID, key)

        -- if key == "gift_box" then
        --     dump(" key is: gift_box ~")
        --     key = "vip_store"
        -- end
        if vipValStr == "0" or vipValStr == "" then
        elseif key == "vip_store" then
            if self.vipStoreState then
                local cell = require("game.Vip.VipDetailCell_store").new()
                baseNode:addChild(cell)
                local cellSize = cell:getContentSize()
                cell:setPosition(cc.p(0, -cellSize.height))
                height = height + cellSize.height
            end
        else
            local cell = vipCell.new({
                index = self.vipIndex,
                itemID = itemID,
                key = key
                })

            baseNode:addChild(cell)
            local x = 10
            if xn == 1 then
                x = self.viewSize.width*0.5
            elseif xn == 0 then
                height = height + cellHeight
            end
            cell:setPosition(cc.p(x, 0 - height))
            xn = xn+1
            if xn == 2 then
                -- yn = yn + 1
                xn = 0
            end
        end
    end
    self.m_container:addChild(baseNode)
    -- local height = cellHeight * yn
    baseNode:setPositionY(height)
    self.m_scrollView:setContentSize(cc.size(self.viewSize.width, height))
    self.scrollviewTouch = true
    if self.viewSize.height >= height then
        self.m_scrollView:setContentOffset(cc.p(0, self.viewSize.height - height))
        self.m_scrollView:setTouchEnabled(false)
        self.scrollviewTouch = false
    else
        self.m_scrollView:setContentOffset(cc.p(0, self.viewSize.height - height))
        self.m_scrollView:setTouchEnabled(true)
    end

end

function vipPageCell:setScrollViewEnabled(beEnable)
    dump("vipPageCell setScrollViewEnabled is: "..tostring(beEnable))
    if self.scrollviewTouch then
        self.m_scrollView:setTouchEnabled(beEnable)
    end
end

------------------------------------------------------ 滚动页面 Ended ------------------------------------------------------
function VipDetailView:getPageCellClass(  )
    return vipPageCell
end

function VipDetailView:getTableViewClassName(  )
    return "game.utility.TableViewCircle"
end

-- Lua_VipDetailCell
function VipDetailView:addDownScrollToNode()
    local vipCount = 10    
    if VipUtil:call("isSVIP") then
        vipCount = vipCount + VipUtil:call("getSvipShowLevel") +1
    end 
    self.vipCount = vipCount
    local listViewSize = self.m_listNode:getContentSize()

    if self.m_tableViewList then
        self.m_tableViewList:removeFromParent()
        self.m_tableViewList = nil
    end

    local function createFunc(index)
        return self:getPageCellClass().new():create({
            viewSize = listViewSize,
            index = index+1
            })
    end

    local function refreshFunc(cell, index)
        cell:refresh({
            index = index+1
            })
    end

    local function cellMoveEvent(cell, index)
        self.m_curVipIndex = index + 1
        self.m_curCell = cell
        self:setDownPageNode()
    end

    self.m_tableViewList = require(self:getTableViewClassName()).new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = self.vipCount,
        cellSize    = listViewSize,
    })

    self.m_listNode:addChild(self.m_tableViewList)
    self.listViewSize = listViewSize
    self:moveCellToIndex(self.vipIndex)
end

function VipDetailView:moveCellToIndex(index)
    self.m_tableViewList:moveNextCell(index - 1, true)
end

function VipDetailView:onClickLeftBtn()
    --SVIP功能未开,VIP积分检查
    if not VipUtil:call("isSVIP") then
        local maxPoint = VipUtil:call("getMaxPoint")
        if (self.vipPoints >= maxPoint and maxPoint > 0) then
            YesNoDialog:call("show", getLang("103057")) --103057=您的VIP等级已经达到最高，无需继续购买！
            return
        end
    end

    --SVIP积分检查
    local maxPoint = VipUtil:call("getMaxSpoint")
    local point = maxPoint - self.sVipPoints        
    if not self.vipStoreState and point <= 0 and maxPoint > 0 then
        YesNoDialog:show(getLang("103105"))
        return
    end

    local dictP = CCDictionary:create()
    local view = require("game.CommonPopup.UseToolView"):create(USE_TOOL_VIP_PIC, dictP, "103002")
    PopupViewController:addPopupInView(view)
end

function VipDetailView:onClickRightBtn()
    local dict = CCDictionary:create()
    local view = require("game.CommonPopup.UseToolView"):create(USE_TOOL_VIP_ACTIVITY, dict, "103003")
    PopupViewController:addPopupInView(view)
end

return VipDetailView

