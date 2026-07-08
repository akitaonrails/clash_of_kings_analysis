-- 回归活动页面
local BackServerActView = class("BackServerActView", PopupBaseView)

function BackServerActView:ctor(size) 
    Drequire("game.activity.backserver.act.BackServerActView_ui"):create(self, 0,size)
    self.ctrl = require("game.activity.backserver.act.BackServerActCtl").getInstance()
end

function BackServerActView:create(size)
	local node = BackServerActView.new(size)
	if node:initNode() then return node end
end

function BackServerActView:initNode()	
    -- 子页的父结点
    self.m_contentNodes = {self.ui.m_content4,self.ui.m_content1}
    -- 子页实例
    self.m_contentRoots = {}
    -- 创建子页实例的类路径
    self.m_contentRootNames = self:getContentRoottNames()
    -- 获取子页创建的数据
	self.m_contentDatas = {
		handler(self,self.getBpData),
		handler(self,self.getLibaoData),
	}
    self.m_switchNames = {
		getLang('364001'), -- 回归任务
		getLang('364002') -- 回归特惠
	}
	self.m_switchNamesIds = {
		"364001",
        "350402"
	}
    self.m_libaoTabIndex = 2
    self:setSwitch()
    self.ui.m_tipBtn:setVisible(false)

    return true
end

function BackServerActView:getContentRoottNames(  )
	return {
        "game.activity.backserver.act.BackServerBPView",
		"game.activity.backserver.act.BackServerActLibao",
	}
end
function BackServerActView:getBpData()
	return {}
end
function BackServerActView:getLibaoData()
	return {}
end

function BackServerActView:refreshUI()
end

function BackServerActView:onEnter()
    UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("364000"))
end

function BackServerActView:setSwitch()
    local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,56,bw},parKey="BackServerAct",oneTimeFlag=self.m_switchNamesIds},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function BackServerActView:toggleIdx(switchIdx)
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	
	self.m_curIdx = switchIdx

	for i,v in ipairs(self.m_contentNodes) do
		v:removeAllChildren()
		v:setVisible( i == switchIdx )
	end

	self.ui.m_touchBtn:setVisible(false)

	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
        content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		-- self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end

return BackServerActView