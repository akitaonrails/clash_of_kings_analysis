
local SBFCampStageView = class("SBFCampStageView", PopupBaseView)
local SBFStageCell = class("SBFStageCell", cc.TableViewCell)
local CUR_TUEN = 1
function SBFStageCell:create(listNode)
    local cell = SBFStageCell.new()
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFStageCell_ui"):create(cell, 0)
    return cell
end

function SBFStageCell:ctor()
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
    self.m_campCtrl = SBFCampCtrl.getInstance()
end

function SBFStageCell:refreshCell(data,index)
   self.idx = index
   local bg = "tiankongzhanchang08.png"
   local curStage = self.m_campCtrl:getDetailById(tonumber(data.stage))
   if table.isNilOrEmpty(curStage) then
        return
   end
  
   self.m_des = curStage.des
   self.m_data = data
   self.hasInit = false
   self.ui.m_timeLbl:setColor(cc.c3b(174,255,248))
   self.ui.m_timeLeft:setColor(cc.c3b(255,252,0))
   self.ui.m_name:setColor(cc.c3b(47, 57, 92))
   self.ui.m_timeLeft:setVisible(false)
   self.ui.m_leftTimeNode:setPositionY(0)
   if tonumber(data.stage) == SBFCampCtrl.getInstance().m_subFSM and CUR_TUEN == tonumber(self.m_campCtrl.m_loop) then
        self.m_time =  self.m_campCtrl:getStageEndTime(data.stage)
        self.hasInit = true
        self:update()
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
        bg = "tiankongzhanchang09.png"
        self.ui.m_timeLeft:setVisible(true)
        self.ui.m_timeLbl:setColor(cc.c3b(255, 248, 174))
        --self.ui.m_timeLeft:setColor(cc.c3b(255,248,174))
        self.ui.m_name:setColor(cc.c3b(255, 248, 174))
        self.ui.m_leftTimeNode:setPositionY(5)
   end
   local frame = CCLoadSprite:call("getSF", curStage.icon.. ".png" )
   if frame then
        self.ui.m_icon:setSpriteFrame(frame)
   end
   self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("getSF", bg))
   self.ui.m_name:setString(getLang(curStage.name))
   self.ui.m_timeLbl:setString(data.day)
   
end
-- 倒计时
function SBFStageCell:update()
    if not self.hasInit then
        return
    end
    local curTime = getTimeStamp()    
    if curTime > self.m_time then
        -- 本轮结束
        self.hasInit = false
        return
    elseif curTime <= self.m_time then
        -- 剩余时间
        self.ui.m_timeLeft:setString(getLang("52661027",format_time(self.m_time - curTime)))
    end
end

function SBFStageCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "GodGift.SelectDone")
   -- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function SBFStageCell:onExit()
    unregisterScriptObserver(self, "GodGift.SelectDone")
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function SBFStageCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_cardSp, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
end

function SBFStageCell:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_cardSp, x, y) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
		
        CCSafeNotificationCenter:postNotification("SELECT_CAMP",CCInteger:create(atoi(self.idx)))
    end
end

-- 设置选中状态
function SBFStageCell:setSelect(id)
    local color = cc.c3b(47, 57, 92)
    if id == self.idx then
        color = cc.c3b(0, 0, 0)
    end
    if self.m_campId == SBFCampCtrl.getInstance().m_cId then
        color = cc.c3b(255, 248, 174)
    end
    --self.ui.m_name:setColor(color)
end
-- 说明
function SBFStageCell:onHelpClick()
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang(self.m_des),{textColor=cc.c3b(184,172,132)})
    PopupViewController:addPopupView(view)
end


function SBFCampStageView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SBFCampStageView.ccbi",0,nil,true,{
        'onClickClose','onReturnButtonClick','onLeftClick','onRightClick'
    })
	self:initView()
end
-- initView -- 初始化视图
function SBFCampStageView:initView()
	self.m_campCtrl = SBFCampCtrl.getInstance()
    local data = self.m_campCtrl:getStageData()
    table.sort( data, function(a, b)
        return tonumber(a.order) < tonumber(b.order)
    end)
    self.m_type = self.m_campCtrl.m_curMainFSM
    self.m_turn =  tonumber(self.m_campCtrl.m_loop)
    CUR_TUEN = self.m_turn
    self.m_data = self.m_campCtrl:getStageByType(self.m_type)
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then    
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
    self:initTableView()
    self:showView()
    return true
end

function SBFCampStageView:onEnter()
    self.ui.m_titleTxt:setString(getLang('52661028'))
    UIComponent:call("showPopupView", 5)
    registerScriptObserver(self, self.onSelectCamp, "SELECT_CAMP") 
	registerScriptObserver(self, self.showView, "ANGEL_CAMP_BACK")
end

function SBFCampStageView:onExit()
	unregisterScriptObserver(self, "ANGEL_CAMP_BACK")
    unregisterScriptObserver(self, "SELECT_CAMP")
    --gNotifierCenter:ignoreScope(self)
end

function SBFCampStageView:onSelectCamp(pObj)
    if pObj then
        local cInt = tolua.cast(pObj, "CCInteger")
        if cInt then
			self.m_selectId = cInt:getValue()
            for i,v in pairs(self.m_cellTbl) do
                v:setSelect(self.m_selectId)
            end
        end
    end
end

function SBFCampStageView:showView()
    self.m_data = self.m_campCtrl:getStageByType(self.m_type,self.m_turn)
    table.sort(self.m_data, function(d1, d2)   
        return tonumber(d1.stage) < tonumber(d2.stage) 
    end)

    local index = 1
    for i = 1, #self.m_data, 1 do
        if tonumber(self.m_data[i].stage) == SBFCampCtrl.getInstance().m_subFSM then
            index = i
        end
    end
   
    local offsetIndex = #self.m_data - index
	local height = self.ui.m_listNode:getContentSize().height
	local offset = height - offsetIndex * 130
	local maxOffset = 0
	local minOffset = height - self.m_tableView:getContentSize().height
	if offset > maxOffset then
		offset = maxOffset
	end
	if offset < minOffset then
		offset = minOffset
	end
	self.m_tableView:setContentOffset(cc.p(0, offset))

	self.m_tableView:reloadData()
    local curStage = self.m_campCtrl:getDetailById(self.m_campCtrl.m_subFSM)
    if curStage == nil then
        return
    end
    local mainStage = {getLang("52661290"),getLang("52661291"),getLang("52661292")}
    self.ui.m_stageName:setString(mainStage[self.m_type])
    self.ui.m_banner:setSpriteFrame(CCLoadSprite:call("loadResource", "tiankongzhanchangstage"..self.m_type..".png"))
    self.ui.m_turnNode:setVisible(false)
    if self.m_type == 2 then
        self.ui.m_turnLab:setString(self.m_turn.."/"..self.m_campCtrl.m_maxLoop)
        self.ui.m_turnNode:setVisible(true)
    end
    for i = 1, 3, 1 do
        local sp = CCLoadSprite:call("loadResource", i == self.m_type and "tiankongzhanchangbuchong22.png" or "tiankongzhanchangbuchong23.png")
        self.ui["m_pBookMark"..i]:setSpriteFrame(sp)
    end
    
    self.ui.m_rand:setString(getLang("52661040"))
end
function SBFCampStageView:initTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,self.ui.m_listNode:getPositionY()))
    local size =self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_cellTbl = {}
end

function SBFCampStageView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end
    local  cell = SBFStageCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.m_data[luaIdx],luaIdx)
        self.m_cellTbl[idx] = cell
    end
	return cell
end

function SBFCampStageView:numberOfCellsInTableView()
    return math.ceil(#self.m_data)
end

function SBFCampStageView:numberOfGridsInCell()
    return 1
end

function SBFCampStageView:gridSizeForTable()
    return 640, 145
end

function SBFCampStageView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end

function SBFCampStageView:onTouchBegan(x, y)
    self.m_offset = self.m_tableView:getContentOffset()
    self.touchPoint = ccp(x, y)
    self.horizontal = false
    self.vertical = false
    return true
end

function SBFCampStageView:onTouchMoved(x, y)
    local distance = ccpDistance(self.touchPoint, ccp(x,y))
    if distance > 10 then
        if self.horizontal == false and self.vertical == false then
            if math.abs(x - self.touchPoint.x) > math.abs(y - self.touchPoint.y) then
                self.horizontal = true
                self.vertical = false
            else
                self.horizontal = false
                self.vertical = true
            end
        end
    end
end

function SBFCampStageView:onTouchEnded(x, y)
    if self.horizontal then
        if x - self.touchPoint.x < 0 and self.m_type < 3 then
            -- if self.m_type == 2 and self.m_turn < tonumber(self.m_campCtrl.m_maxLoop) then
            --     self.m_turn = self.m_turn + 1
            -- else
            --     self.m_type = self.m_type + 1
            -- end
            self:right()
        elseif  x - self.touchPoint.x > 0 and self.m_type > 1 then
            -- if self.m_type == 2 and self.m_turn > 1 then
            --     self.m_turn = self.m_turn - 1
            -- else
            --     self.m_type = self.m_type - 1
            -- end
            self:left()
        end
        self:showView()
    end
end

-- 往左翻页
function SBFCampStageView:onLeftClick()
    -- self.m_type = self.m_type - 1 < 1 and self.m_type or self.m_type - 1
    -- if self.m_type == SkyMainStageType.SKY_FIGHT then
    --     self.m_turn = self.m_turn - 1 < 1 and self.m_turn or self.m_turn - 1
    -- end
    self:left()
    self:showView()
end
-- 往右翻页
function SBFCampStageView:onRightClick()
    -- self.m_type = self.m_type + 1 > 3 and self.m_type or self.m_type + 1
    -- if self.m_type == SkyMainStageType.SKY_FIGHT then
    --     self.m_turn = self.m_turn + 1 > tonumber(self.m_campCtrl.m_maxLoop) and self.m_turn or self.m_turn + 1
    -- end
    self:right()
    self:showView()
end

function SBFCampStageView:left()
    if self.m_type == 2 and self.m_turn > 1 then
        self.m_turn = self.m_turn - 1
    else
        self.m_type = self.m_type - 1
    end
    CUR_TUEN = self.m_turn
end

function SBFCampStageView:right()
    if self.m_type == 2 and self.m_turn < tonumber(self.m_campCtrl.m_maxLoop) then
        self.m_turn = self.m_turn + 1
    else
        self.m_type = self.m_type + 1
    end
    CUR_TUEN = self.m_turn
end
return SBFCampStageView
