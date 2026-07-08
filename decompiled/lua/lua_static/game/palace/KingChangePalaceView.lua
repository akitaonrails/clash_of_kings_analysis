
-- 王座装扮 视图


local KingChangePalaceView = class("KingChangePalaceView", PopupBaseView)

function KingChangePalaceView:create()
    self.ctrl = require("game.palace.KingChangePalaceController"):getInstance()
    local view = KingChangePalaceView.new()
    self.ctrl:initDyRes()
    Drequire("game.palace.KingChangePalaceView2_ui"):create(view, 0)
    if view:initView() then return view end
end

function KingChangePalaceView:initView()
    -- UIComponent:call("showPopupView", 1)
    self:setTitleName(getLang("52247181"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn,getLang("102137"))
    self.ui.m_jihuoLabel:setString(getLang("52247182"))
    self.ui.m_notKingTip:setString(getLang("52247184"))

    local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    local newNodeSize = CCSizeMake(640, 400)
	self.m_tableView = require("game.utility.TableViewMultiCol").new(newNodeSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setTouchEnabled(true)
    self.m_tableView:setPositionX(10)
	self.ui.m_list:addChild(self.m_tableView)

    local size = self:getContentSize()
    self.ui.m_list:setPositionY( 300 ) --size.height - 830 )

    local newSize = cc.size(size.width, size.height - 430 - 300)
    self.m_tableView:setContentSize(newSize)
    -- self.ui.m_bottomNode:setPositionY( size.height - 1130)
    -- self.m_tableView:reloadData()
    return true
end

function KingChangePalaceView:gridAtIndex(tab, idx)
    if (idx >= #self.m_data) then return end
	local cell = tab:dequeueGrid()
    -- dump(self.m_data)
    -- dump(idx)
    idx = idx+1
    local skinData = self.m_data[idx]
    if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:refreshCell(skinData) end
	else
        local node = Drequire("game.palace.KingChangePalaceSkinCell"):create(skinData,idx)
        node:setTag(666)
		cell = cc.TableViewCell:create()
        node.newParentNode = self.m_list
		cell:addChild(node)
    end
    return cell
end

function KingChangePalaceView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum /3 + (cellNum % 3 == 0 and 0 or 1))
end

function KingChangePalaceView:numberOfGridsInCell(tab)
	return 3
end

function KingChangePalaceView:gridSizeForTable(tab)
	return 200, 200
end

function KingChangePalaceView:onEnter(  )
    registerScriptObserver(self, self.updateData, "KingChangePalace_updateData")
    registerScriptObserver(self, self.updateUseSkin, "KingChangePalace_updateSkin")
    registerScriptObserver(self, self.changeSelectSkin, "KingChangePalace_changeSelectSkin")

     self.ui.m_notKingTip:setVisible( false )
    -- self.ui.m_useBtn:setVisible( false )
    self.ui.m_jihuoLabel:setVisible( false )

    self.ctrl:getAllPalaces()

    local world = ThroneVirtualWorld:call("createForLua")
    local worldScale = 0.4
	if nil ~= world then
        world:setScale(worldScale, worldScale)
		world:setPosition(320, 100)
		self.ui.m_nodeWorld:addChild(world)
        self.world = world
	end

    --以下是本地测试代码
    -- local testData = {}
    -- testData.useSkinId = "2222"
    -- self.ctrl:setData(testData)
end

function KingChangePalaceView:onExit(  )
    unregisterScriptObserver(self, "KingChangePalace_updateData")
    unregisterScriptObserver(self, "KingChangePalace_updateSkin")
    unregisterScriptObserver(self, "KingChangePalace_changeSelectSkin")
    self.ui.m_nodeWorld:removeAllChildren()

end

function KingChangePalaceView:changeSelectSkin()
    local data = self.ctrl:getCurSelectSkinData()
    self:updateSelectSkin(data)
end

--数据发生改变，更新界面
function KingChangePalaceView:updateData()
    local skins = self.ctrl:getSkins()
    self.m_data = skins
    -- self.ui:setTableViewDataSource("m_table", skins)
    local curUseSkinId = self.ctrl:getCurUseSkinId()
    for k,  v in pairs(skins) do
        if v.id == curUseSkinId then
            self:updateSelectSkin(v)
        end
    end
    self.m_tableView:reloadData()
end

--选定的皮肤已经使用，这里更新状态
function KingChangePalaceView:updateUseSkin()
    local data = self.ctrl:getCurSelectSkinData()
    self:updateSelectSkin(data)
end

--更新使用按钮的状态，如果是当前使用中的按钮则设置为灰色
function KingChangePalaceView:updateSelectSkin(data)
    self.ui.m_skinName:setString(getLang(data.name))
    self.ui.m_info:setString(getLang("52247183"))

    if nil ~= self.world then
        self.world:call("updateSkin", data.picture)
    end

    local infoStr = getLang("110077")
    if data.effectLangs ~= nil and #data.effectLangs > 0 and data.effectLangs[1] ~= "nil" then 
        for i = 1, #data.effectLangs, 1 do
            infoStr = infoStr .. getLang(data.effectLangs[i]).. DataController.LuaEffectController:getEffectFormatStr(data.effectIds[i],data.effectValues[i]) .. " "
        end
    end
    
    self.ui.m_pinfo:setString(infoStr)

    local isCurUseSkin = self.ctrl:getCurUseSkinId()==data.id
    local isKing = self.ctrl:isKing()
    self.ui.m_notKingTip:setVisible( not isKing )
    self.ui.m_useBtn:setEnabled( isKing and not isCurUseSkin)
    self.ui.m_jihuoLabel:setVisible( isCurUseSkin )
    self.ui.m_useBtn:setVisible(not isCurUseSkin)

end

--使用按钮点击了
function KingChangePalaceView:onUseBtnClick()
    -- dump("点击使用")
    self.ctrl:sendSelectNewSkin()
end

return KingChangePalaceView