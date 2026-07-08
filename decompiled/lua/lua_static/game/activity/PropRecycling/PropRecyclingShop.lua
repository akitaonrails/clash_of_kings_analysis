-- @Author:fenghaibin 
-- @Date: 2022-07-05
-- @Description: 不稳定智慧商店layer

local PropRecyclingShop = class("PropRecyclingShop", function() 
    return cc.Layer:create() 
end)

local MSG_TOOL_CHANGE = "msg.tool.change"

local PropRecycCtl = require("game.activity.PropRecycling.PropRecyclingController").getInstance()
function PropRecyclingShop:ctor(param)
   
end


function PropRecyclingShop:create(param)
    local view = PropRecyclingShop.new()
   -- Drequire("game.activity.PropRecycling.PropRecyclingShop_ui"):create(view, 0)
    utils.getExtendClass( "Template_ui" ):create(view,"PropRecyclingShop.ccbi",0,param.viewSize,true)
	view:initView(param)
    return view 
end 

function PropRecyclingShop:initView(param)
    self.m_score  = 0
    self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    self:initTableView()
    
   -- self:refreshView(param)
end

function PropRecyclingShop:getDataBack(tbl )
    local shopTbl = PropRecycCtl:getShopItemInfo()
    self.ui.m_pLabelScore:setString(tbl.score or 0)
    self.m_score =  tonumber(tbl.score) or 0
    self:refreshView(shopTbl)

    local width =  (self.ui.m_pLabelScore:getContentSize().width  + 57 + 5) 
    self.ui.m_pNode2:setPositionX(640-width)
end


function PropRecyclingShop:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end


function PropRecyclingShop:updateTime(dt)
 
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
	--	self.ui.m_lbTime:setString(CC_SECTOA(self.m_leftTime))
        self.ui.m_lbTime:setString(getLang('52802908', CC_SECTOA(self.m_leftTime)))
	end
	if self.m_leftTime <= 0 then
			local now = getWorldTime()
			
			if  now < self.endTime then -- 进行中
				self.m_leftTime = self.endTime - now
				--self.ui.m_lbTime:setString(CC_SECTOA(self.m_leftTime))
			elseif  self.endTime <= now then -- 已结束
				self.ui.m_lbTime:setString(getLang("4249604"))
				self:closeSchedule()
			else -- 未开始或者没有数据
				local langId = self.date or "4249603"
				self.ui.m_lbTime:setString(getLang(langId))
				self:closeSchedule()
			end
	end

end

function PropRecyclingShop:onBuyClicked( dict )
    -- local shopId = dict:objectForKey("shopId"):getCString()
    -- local count = dict:objectForKey("count"):getValue()
    -- if shopId and count and count > 0 then
	-- 	PropRecycCtl:storeBuy(shopId, count)
	-- end
     local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
        local function confirmBuy(  )
          	PropRecycCtl:storeBuy(shopId, count)
        end
        local shopData = table.find(self.m_data, function(cur)
            return cur.targetId == shopId
        end)
       -- local itemName = utils.getItemNameByItemId(shopData:getCurrencyId())
        local  price = shopData:getItemSellPrice()
        local costNum = count * tonumber(shopData:getItemSellPrice())
        local _tips = getLang("52045671", costNum,  getLang("52802819"))
        YesNoDialog:call("showYesNoFun", _tips, cc.CallFunc:create(confirmBuy),getLang("confirm"), nil, getLang("cancel_btn_label"))
    end
end

function PropRecyclingShop:onEnter()
    registerScriptObserver(self, self.onBuyClicked, "on_PropRecycling_shop_buy")
    gNotifierCenter:listen("PropRecyclingShop_update", self.getDataBack, self)
--    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    PropRecycCtl:repStoreData()

    self.activityObj = ActivityController:call("getActObj", PropRecycCtl:getActivityId())
    self.endTime = tonumber(self.activityObj:getProperty("endTime"))
   if not self.v_scheduleId and  self.endTime > getTimeStamp() then
        self.m_leftTime = 0
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime()
   else 
        if self.endTime > getTimeStamp() then 
            self.ui.m_lbTime:setString(getLang("4249604"))
        end 
   end
end 


function PropRecyclingShop:onExit()
    unregisterScriptObserver(self, "on_PropRecycling_shop_buy")
    gNotifierCenter:ignore("PropRecyclingShop_update", self.getDataBack, self)
    self:closeSchedule()
	--unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end 

function PropRecyclingShop:refreshView(param)
	if not table.isNilOrEmpty( param ) then
        local data = param
        table.sort(data, function(a,b)
            return atoi(a.order) < atoi(b.order)
        end)
		self.m_data = data
       -- local offset = self.m_tableView:getContentOffset()
        self.m_tableView:reloadData()
      -- self.m_tableView:setContentOffset(offset)
            
	end
end

function PropRecyclingShop:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function PropRecyclingShop:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.PropRecycling.PropRecyclingShopCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx,self.m_score)
    return cell
end

function PropRecyclingShop:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 2) or 2
end

function PropRecyclingShop:numberOfGridsInCell()
    return 2
end

function PropRecyclingShop:gridSizeForTable()
    return 320, 218
end

return PropRecyclingShop