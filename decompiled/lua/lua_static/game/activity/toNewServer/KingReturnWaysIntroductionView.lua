---王者归来 新玩法介绍界面
local KingReturnWaysIntroductionView = class("KingReturnWaysIntroductionView", cc.Layer)


function KingReturnWaysIntroductionView:ctor(viewSize) 
     
	  CCLoadSprite:call("loadDynamicResourceByName", "king_return_face1")
	  Drequire("game.activity.toNewServer.KingReturnWaysIntroductionView_ui"):create(self, 0,viewSize)	
      self.controller =  require("game.activity.toNewServer.KingReturnWaysIntroductionCtr").getInstance()
      self.curIndex = 1

end

function KingReturnWaysIntroductionView:create(viewSize)

	local node = KingReturnWaysIntroductionView.new(viewSize)
	if node:initNode() then return node end
end

function KingReturnWaysIntroductionView:initNode( )	
	
    self.controller:reqData()
    self:createTableViewCircle()
   
	return true
end
function KingReturnWaysIntroductionView:createTableViewCircle()
    local listViewSize = self.ui.m_nodeList:getContentSize()

    local function createFunc(index)
        local cell = Drequire("game.activity.toNewServer.KingReturnWaysIntroductionCell"):create( self:getContentSize())
        cell:refreshCell(self.controller.data[index + 1])
		return cell
	end

    local function refreshFunc(cell, index)
      
		cell:refreshCell(self.controller.data[index + 1])
	end

	local function cellMoveEvent(cell, index)
        self.curIndex = index + 1
        self:refreshArrowEnabled(true)
	end
    self.m_tableViewList = Drequire("game.utility.TableViewCircle").new({
		size          = listViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = #self.controller.data,
		cellSize      = listViewSize
	})

	self.ui.m_nodeList:addChild(self.m_tableViewList)
    self:moveCellToIndex(self.curIndex)
end
function KingReturnWaysIntroductionView:refreshArrowEnabled(isEnabled)
    for i = 1, 2 do
        -- body
        self.ui["m_btnArrow"..i]:setEnabled(isEnabled)
    end
end
function KingReturnWaysIntroductionView:moveCellToIndex(index,showAciton)
	
	if showAciton and showAciton == true then
		self.m_tableViewList:moveNextCell(index - 1, false)
	else
		self.m_tableViewList:moveNextCell(index - 1, true)
	end
end


function KingReturnWaysIntroductionView:onClickLeftBtn()
    -- body
    self.curIndex = self.curIndex - 1
    self:moveCellToIndex(self.curIndex,true)
    self:refreshArrowEnabled(false)
end
function KingReturnWaysIntroductionView:onClickRightBtn()
    -- body
    self.curIndex = self.curIndex + 1
    self:moveCellToIndex(self.curIndex,true)
    self:refreshArrowEnabled(false)
end
function KingReturnWaysIntroductionView:refreshUI( )
   self.m_tableViewList:reloadData()
end


function KingReturnWaysIntroductionView:onClickBtnGetRewad( ... )
   self.ui.m_btnGetReward:setEnabled(false)
   self.controller:reqFreeReward()  
  end



function KingReturnWaysIntroductionView:onEnter( )
	
  
    registerScriptObserver(self, self.refreshUI, "KingReturnWaysIntroductionView_refresh")
  
  
end

function KingReturnWaysIntroductionView:onExit( )
   
	  unregisterScriptObserver(self, "KingReturnWaysIntroductionView_refresh")
	
end


return KingReturnWaysIntroductionView