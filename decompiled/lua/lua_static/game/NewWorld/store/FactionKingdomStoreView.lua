
local FactionKingdomStoreView = class('FactionKingdomStoreView', PopupBaseView)

local REFRESH_LIMIT_TIME = 5
local REFRESH_LIMIT_TIME_TAIL = 5 * 60
local cellHeight = 92


function FactionKingdomStoreView:ctor(viewSize)
   
	Drequire("game.NewWorld.store.FactionKingdomStoreView_ui"):create(self,0,viewSize)
	
	--self:initBase()
end

function FactionKingdomStoreView:create(param)
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    local view = FactionKingdomStoreView.new()
	if view:initView(param) then 
    	return view 
    end
end

function FactionKingdomStoreView:onCleanup()
	
end

function FactionKingdomStoreView:updateHelpTable()
	-- body
     
	self.ui.m_pNodeTableView:removeAllChildren()
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	local size = self.ui.m_pItemTableView:getContentSize()

    local m_pItemTableViewY = self.ui.m_pItemTableView:getPositionY();
    self.m_tableView = require("game.utility.TableViewMultiCol").new(cc.size(size.width,m_pItemTableViewY))
    
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
	
    self.m_tableView:setPosition(cc.p(-size.width/2,-m_pItemTableViewY))
    self.ui.m_pNodeTableView:addChild(self.m_tableView)

	--utils.requestServer( 'mall.data', {{"mallId", CCString:create(mallId)}}, nil, callBack )
end

function FactionKingdomStoreView:gridAtIndex(tab, idx)
    -- local luaIdx = idx + 1
    -- if luaIdx > #self.viewItems then return end
    
       local cell = tab:dequeueGrid()
    -- local itemData = self.viewItems[luaIdx]
    -- dump(itemData,"itemData")

    local index = idx+1
	if index >  #self.goodsArray then
		-- body
		return 
	end
    local  itemdata = self.goodsArray[index]
    if not cell then 
        cell = Drequire("game.NewWorld.store.FactionKingdomStoreCell"):create(itemdata) 
    else 
        cell:updateItem(itemdata)
    end	
	return cell
end

function FactionKingdomStoreView:numberOfCellsInTableView()
   return  math.ceil(#self.goodsArray / 2)
end

function FactionKingdomStoreView:numberOfGridsInCell()
    return 2
end

function FactionKingdomStoreView:gridSizeForTable()
    return 320, 167
end

-- utils.requestServer( 'mall.buy', 
-- {{"mallId",CCString:create(mallId)},{"targetId",CCString:create(targetId)}, {"num",CCInteger:create(num)}},nil, function ( tbl ) 
-- 	self:parseBuyData(tbl)
-- 	self:reqShopData("131")
-- end ,nil)
function FactionKingdomStoreView:initView(param)
    
	 self:setTitleName(getLang("671959"))
	 self.goodsArray = param.goodsArray
	 self.ctl = require("game.NewWorld.store.FactionKingdomStoreCtl").getInstance()
	 self:setGlodImage()
     self:updateHelpTable()
	return true
end

function FactionKingdomStoreView:setGlodImage()
	-- body 
	dump(param,"@@@param")
     
	if #self.goodsArray > 0 then
		-- body
		local priceImg = self.goodsArray[1].currId
		
	    utils.resetItemIcon(self.ui.m_pSpritePrice,priceImg)
		self.priceID = priceImg

		self:updateInfo()
	end
	
	
end

function FactionKingdomStoreView:updateInfo()
	-- body
	self.ui.m_pLabelTTF7:setString(getLang("52248164", self.ctl:getCurrenciesNums(self.priceID)))
end

function FactionKingdomStoreView:updateView(param)
	-- body
	self.goodsArray = param.goodsArray
	self:setGlodImage()
	self:updateHelpTable()
end

function FactionKingdomStoreView:udpateViewCell(param,targetId)
	-- body
	self.goodsArray = param.goodsArray
	for  k,v  in pairs(self.goodsArray) do
		if v.targetId == targetId then
			-- body
			gNotifierCenter:trigger("FactionKingdomStoreCell_update",v)
			return   
		end
	end
end
function FactionKingdomStoreView:onConfirmBuy(dict)
	-- body
	local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
         
		 self.targetId = tbl.shopId
		 self.ctl:storeBuy(tbl.shopId,tbl.count,function (tbl)
		-- body
		   
		    self.ctl:repStoreData(function (param)
			-- body
		      	self:udpateViewCell(param,self.targetId)
			    self:updateInfo()
		  end)
	 end)
      
    end
end
function FactionKingdomStoreView:onEnter()
    registerScriptObserver(self, self.onConfirmBuy, "FactionKingdomStore_buy")
	registerScriptObserver(self, self.updateView, "FactionKingdomStore_update")
end

function FactionKingdomStoreView:onExit()
	unregisterScriptObserver(self, "FactionKingdomStore_buy")
	unregisterScriptObserver(self, "FactionKingdomStore_update")
end


return FactionKingdomStoreView