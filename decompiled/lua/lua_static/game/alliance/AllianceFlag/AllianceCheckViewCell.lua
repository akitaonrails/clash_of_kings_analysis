-- @Author: tangwen
-- @Date:   2019-06-06 14:03:14
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-16 14:15:21
local AllianceCheckViewCell = class("AllianceCheckViewCell", cc.Layer)
local AllianceFlagMgrInst = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance()

function AllianceCheckViewCell:ctor()
end
   

function AllianceCheckViewCell:create()
    local view = AllianceCheckViewCell.new()
    Drequire("game.alliance.AllianceFlag.AllianceCheckViewCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function AllianceCheckViewCell:onEnter()

end

function AllianceCheckViewCell:onExit()
  
end

function AllianceCheckViewCell:initView()

	self.ui.m_btnClick:setSwallowsTouches(false)

	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            if isTouchInside(self.ui.m_selBg, x, y) then
            	-- cclog("set m_touchMove nil")
	            self.m_touchMove = nil 
	            self.m_beginPos = cc.p(x,y)
	            return true
            end
        elseif eventType == "moved" then  
        else  
            self.m_touchMove = cc.pGetDistance(self.m_beginPos, cc.p(x, y)) > 10
            -- cclog("onTouch end,,,, %s",self.m_touchMove)
            if not self.m_touchMove and self.m_btnHadClick then
            	self.m_touchMove = nil
            	self.m_btnHadClick = nil
            	if self.m_info.m_callFunc then
					self.m_info.m_callFunc(self.m_idx + 1,self.m_info)
				end
            end
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function AllianceCheckViewCell:refreshCell( info,idx )
	self.m_info = info
	self.m_idx = idx
	local flagPng = info.iconName .. ".png"

	self.ui.m_modifySpr:setSpriteFrame(utils.getSafeSpriteFrame(flagPng,"changeAllianceName.png"))
	local curSel = not not info.m_curSelected
	self.ui.m_selBg:setVisible( curSel )

	local isLock = AllianceFlagMgrInst:flagIsLock(info)
	self.ui.m_lockNode:setVisible(isLock)
	local config = AllianceFlagMgrInst:getLocalData()
	local name = config and config[info.iconId].type_desc or ""
	self.ui.m_lbName:setVisible(name ~= "")
	self.ui.m_lbName:setString(getLang(name))
	if info.lockType == "2" or info.lockType == "3"then
		--info.lockType == "2" 捐献获得 info.lockType == "3"巨龙排名获得
		self.ui.m_lockNode:setVisible(tonumber(info.startTime) == 0)
	end
end

function AllianceCheckViewCell:onBtnClick(pSender, event)
	self.m_btnHadClick = true
end

return AllianceCheckViewCell