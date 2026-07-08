
local KingdomMilepostView = class("KingdomMilepostView",  function( )
    return PopupBaseView:create()
end)


function KingdomMilepostView:create()
    local view = KingdomMilepostView.new()
    Drequire("game.KingdomMilepost.view.KingdomMilepostView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return nil
end

function KingdomMilepostView:initView()
	self:call("setTitleName", getLang(683911)) -- 683911=王国里程碑

	--处理背景图
	local imgSize = self.ui.m_bg:getContentSize()
	local winSize = self:getContentSize()
	local scaleValue = winSize.height / imgSize.height
	self.ui.m_bg:setScale(scaleValue)
	-- self.ui.m_bg:setContentSize(s)
	self.ui.m_bg:setAnchorPoint(0.5,0)
	self.ui.m_bg:setPositionX(winSize.width/2)
	self.ui.m_bg:setPositionY(0)

	if winSize.height <= 1200 then 
		self.ui.m_content:setPositionY(-30)
		self.ui.m_pageTag:setPositionY(0)
	end

    return true
end

function KingdomMilepostView:createPageView(cellnum)
    if self.m_tableView then
		self.m_tableView:removeFromParent()
		self.m_tableView = nil
	end
    self.m_cellCount = cellnum


	self.pageTags = {}
	self.ui.m_pageTag:removeAllChildren()
	for index = 1, self.m_cellCount do
		local pageTag = Drequire("game.KingdomMilepost.view.KingdomMilepostPageCheckBox"):create(false)
		pageTag:setPositionX(index*20)
		self.ui.m_pageTag:addChild(pageTag)
		table.insert(self.pageTags, pageTag)
	end
	self.ui.m_pageTag:setPositionX( 320 - self.m_cellCount*10 - 20 )
	
	self.stageCells = {}
    -- 使用pageview
    local function createFunc(index)
		local cell = Drequire("game.KingdomMilepost.view.KingdomMilepostStageCell"):create(self.data.stages[index+1])
		cell:refreshCell(self.data.stages[index+1])
		table.insert(self.stageCells, cell)
		return cell
	end

    local function refreshFunc(cell, index)
		cell:refreshCell(self.data.stages[index+1])
	end

    local function cellMoveEvent(cell, index)
		self.m_curIndex = index + 1
		self:refresh()
		if self.pageTags[ self.m_curIndex ] ~= nil then 
			self.pageTags[ self.m_curIndex ]:selected(true)
		end
	end

    self.m_tableViewSize = self:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewPage").new({
		size          = self.m_tableViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = self.m_cellCount,
		cellSize      = self.m_tableViewSize
	})

    self.ui.m_content:addChild(self.m_tableView)
	self.m_tableView:setPosition(ccp(0,0))

	for i = 1, self.m_cellCount do
		if self.data.stages[ i ].isCurStage then 
			self.m_curIndex = i
			self:moveCellToIndex(self.m_curIndex)
		end
	end
end

function KingdomMilepostView:GotoPageWithNum(num)
	if num <1 or num > self.m_cellCount then 
		return 
	end
	self.m_curIndex = num
	self:moveCellToIndex(self.m_curIndex)
end

-- 刷新数据
--[[
    数据结构
    {

        stages = {KingdomMilepostPhaseCellData结构} 应该是多个阶段的数据都在这里面
    }
]]
function KingdomMilepostView:updateData(data)
    self.data = data
    -- 此处除了还应该判断是否需要展示上个阶段的结算
    if data.stages ~= nil then 
        self:createPageView(#data.stages)
        -- self.ui:setTableViewDataSource("m_list", data.stages)
    end
end

function KingdomMilepostView:moveCellToIndex(index, showAciton)
	self:refresh()
	if self.m_tableView then
		if showAciton and showAciton == true then
			self.m_tableView:moveNextCell(index - 1, false)
		else
			self.m_tableView:moveNextCell(index - 1, true)
		end
	end
end

function KingdomMilepostView:SetStageRewardGetted(stage)
	if self.stageCells ~= nil then 
		for _, v in pairs(self.stageCells) do
			if v:getStage() == stage then 
				v:SetRewardGetted()
				return
			end
		end
	end
end

function KingdomMilepostView:refresh()
	if self.m_curIndex == 1 then
		self.ui.m_btnLeft:setVisible(false)
		self.ui.m_btnRight:setVisible(true)
	elseif self.m_curIndex == self.m_cellCount then
		self.ui.m_btnLeft:setVisible(true)
		self.ui.m_btnRight:setVisible(false)
	else
		self.ui.m_btnLeft:setVisible(true)
		self.ui.m_btnRight:setVisible(true)
	end

	if self.pageTags~= nil then 
		for _, v in pairs(self.pageTags) do
			v:selected(false)
		end
	end
	self.ui.m_prevStageRedPoint:setVisible(KingdomMilepostController.getInstance():prevStageHasReward(self.m_curIndex))
	self.ui.m_nextStageRedPoint:setVisible(KingdomMilepostController.getInstance():nextStageHasReward(self.m_curIndex))
end


function KingdomMilepostView:onClickLeft(pSender)
	if self.m_curIndex <= 1 then
		return
	end
	if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
	self.m_curIndex = self.m_curIndex - 1
	self:moveCellToIndex(self.m_curIndex, true)
end

function KingdomMilepostView:onClickRight(pSender)
	if self.m_curIndex >= self.m_cellCount then
		return
	end
	if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
	self.m_curIndex = self.m_curIndex + 1
	self:moveCellToIndex(self.m_curIndex, true)
end

return KingdomMilepostView