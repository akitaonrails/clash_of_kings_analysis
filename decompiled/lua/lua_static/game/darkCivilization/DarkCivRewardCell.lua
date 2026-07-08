-- @Author: yanwei
-- @Date:   2019-11-26 20:20:13
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-15 14:00:50
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DarkCivRewardCell = class("DarkCivRewardCell", function ( ) 
	return CCTableViewCell:new() 
end)

function DarkCivRewardCell:create()
	local cell = DarkCivRewardCell.new()
    Drequire("game.darkCivilization.DarkCivRewardCell_ui"):create(cell)
    return cell	
end
	
function DarkCivRewardCell:ctor()
	
end

function DarkCivRewardCell:initTableViewByOwner( ... )
	TableViewSmoker:createView(self.ui, "m_listTableView1", "game.darkCivilization.DarkCivRewardItemCell", 0, 6, "CampIconCell")
end

function DarkCivRewardCell:refreshCell(data , idx)
	if idx == 0 then
		self.ui.m_nodeDis:setVisible(true)
		self.ui.m_nodeRoot:setContentSize(cc.size(580, 280))
		self.ui.m_nodeReward:setPosition(ccp(290, 194))
		self.ui.m_sprBg:setPreferredSize(cc.size(576, 235));
		local canDistribute = data.canDistribute
		local remainNum = tonumber(data.remainNum) or 0
		local maxNum = tonumber(data.maxNum) or 0
    	self.ui.m_btnDis:setEnabled(canDistribute and (remainNum>0))
    	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDis, getLang('9711742'))
    	--数量110127
    	local tabContents = {getLang('110127'), remainNum, '/', maxNum}
    	self.ui.m_leftNum:setString(table.concat( tabContents, ''))
	else
		self.ui.m_nodeDis:setVisible(false)
		self.ui.m_nodeRoot:setContentSize(cc.size(580, 200))
		self.ui.m_nodeReward:setPosition(ccp(290, 115))
		self.ui.m_sprBg:setPreferredSize(cc.size(576, 155));
	end
	self.ui.m_tagLabel1:setString(data.title)
	self.ui.m_lblDesc:setString(data.desc)
    self.ui:setTableViewDataSource("m_listTableView1", data.rwdData)
end

function DarkCivRewardCell:onClickDis( ... )
	--分配
	PopupViewController:call("removeLastPopupView")
	
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceInviteView"), "name")
    dict:setObject(CCString:create('9'), "panelType")
    LuaController:call("openPopViewInLua", dict)
end
return DarkCivRewardCell