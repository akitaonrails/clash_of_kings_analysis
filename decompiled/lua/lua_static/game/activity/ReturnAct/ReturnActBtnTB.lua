--回归活动
local ReturnActBtnTB = class("ReturnActBtnTB")
local ReturnActBtnCell = class("ReturnActBtnCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)


function ReturnActBtnTB:create(tbData,parent,callBack)
	local cell = ReturnActBtnTB.new(tbData)
	if cell:initTB(tbData,parent,callBack) then
		return cell
	end
end

function ReturnActBtnTB:initTB(tbData,parent,callBack)
	local function setBtnSelect(index,isSelect)
		local titleBtnData = self.tbData.data
		if titleBtnData[index] then
		titleBtnData[index].isSelect = isSelect
		end
	end
   
	self.tbData = tbData
	self.callBack = callBack
	self.curIndex = tonumber(tbData.firstSelect) or  1
	setBtnSelect( self.curIndex ,true)
	local CustomUtility = Drequire("Editor.CustomUtility")
	local cellNode = CustomUtility:LoadUi(tbData.cellResName)
	local data =  tbData.data
	local listViewSize = parent:getContentSize()
    

	local function createFunc(index)
		return ReturnActBtnCell:create(data[index + 1],tbData.cellResName,index)
	end

	local function refreshFunc(cell, index)
		cell:refresh(data[index + 1],index)
	end

	local function _numFunc()
		return #data
	end
    local function touchFunc(cell)
		if  cell  == nil then
			return
		 end
		 local idx = cell:getIdx() + 1
		 if self.curIndex == idx then return end
		 --刷新标题按钮
		
		 setBtnSelect( self.curIndex ,false)
		 setBtnSelect( idx ,true)
		 self.curIndex = idx
		 if self.callBack then
			self.callBack(self.curIndex)
		 end
		 if self.m_noteListTableView then
			self.m_noteListTableView:reloadData()
		 end
	end
	if not self.m_noteListTableView then
		self.m_noteListTableView = require("game.utility.TableViewExt").new({
			size        = listViewSize,
			direction   = kCCScrollViewDirectionHorizontal,
			createFunc  = createFunc,
			refreshFunc = refreshFunc,
			numFunc     = _numFunc,
			cellSize    = cellNode:getContentSize(),
			touchFunc = touchFunc,
		})
		parent:addChild(self.m_noteListTableView)
	else
		self.m_noteListTableView:reloadData()
    end

    return true
end

-----------------------------------
function ReturnActBtnCell:create(info , ccbi,index)
	ccbi = ccbi or "RebateAreaMainCell"
	local cell = ReturnActBtnCell.new()
	utils.getExtendClass( "Template_ui" ):create(cell, ccbi..".ccbi",0,nil,true,{})
	cell:refresh(info,index)
    return cell	
end
function ReturnActBtnCell:refresh(info , idx)
	self.index = idx + 1 
	if self.ui.m_iconNode then
	   self.ui.m_iconNode:removeAllChildren()
	   local spr = getSafeSprite(info.icon, "Ativity_iconLogo_1.png")
	   self.ui.m_iconNode:addChild(spr)
	end
	self.ui.m_objName:setString(info.title)
	self:setSelect(info.isSelect)
	self:setRed(info.red)
end
function ReturnActBtnCell:setSelect( isTrue )
	self.ui.m_beSelectSpr:setVisible(isTrue)
end
function ReturnActBtnCell:setRed(red)
	if self.ui.m_redPoint then
		self.ui.m_redPoint:setVisible( red > 0 )
	end
end
function ReturnActBtnCell:refreshRed(ref)
	local tbl = dictToLuaTable(ref)
	local index = tonumber(tbl.index or -1)
	if index ~= self.index then
		return
	end
	self:setRed(tonumber(tbl.red or 0))
end
function ReturnActBtnCell:onEnter()
    registerScriptObserver(self, self.refreshRed, "ReturnActBtnCell_refreshRed")
end
function ReturnActBtnCell:onExit()	
	unregisterScriptObserver(self, "ReturnActBtnCell_refreshRed")
end
return ReturnActBtnTB
