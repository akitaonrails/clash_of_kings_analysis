-- @Author: yanwei
-- @Date:   2020-11-23 20:15:31
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-22 09:31:56
-- 阵法的每一个位置
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTNewPositionItem = class("FTNewPositionItem",cc.Node, FTIconBase)
function FTNewPositionItem:create(index)
    local node = FTNewPositionItem.new()
    Drequire("game.formationTrain.new.main.FTNewPositionItem_ui"):create(node,0)
	if node:initItem(index) then
		return node
	end
end

function FTNewPositionItem:initItem( index )
	self.index = index
	self.control = FormationTrainCtr:getInstance()
	return true
end

function FTNewPositionItem:refreshItem( info, page )
	self.info = info
	self.page = page

	if info then
		self.ui.m_nContent:setVisible(true)
		self:setNormalPros({icon = self.ui.m_icon, bg = self.ui.m_kuang_bg, name_level = self.ui.m_name, pros = self.ui.m_prosNode,}, info)
	else
		self.ui.m_nContent:setVisible(false)
	end

end

function FTNewPositionItem:showItem(  )
	-- 生效位置
	self.ui.m_light:setVisible(true)
	self.ui.m_light:setOpacity(0)
	self.ui.m_light:runAction(cc.Sequence:create(cc.FadeIn:create(0.5), cc.FadeOut:create(0.5), cc.CallFunc:create(function (  )
		self.ui.m_light:setOpacity(255)
		self.ui.m_light:setVisible(false)
	end)))
end

function FTNewPositionItem:jumpToChange()
	-- 跳转更换
	local FTNewChangeView = Drequire('game.formationTrain.new.main.FTNewChangeView')
	local view = FTNewChangeView:create(self.page, self.index)
	PopupViewController:addPopupInView(view)
end

function FTNewPositionItem:onClickSelf(  )
	--点击自己
	if self.info then
		--9711858=更换
		local FTNewDetailView = Drequire('game.formationTrain.new.main.FTNewDetailView')
		local view = FTNewDetailView:create(self.info, {btns = {{title = getLang('9711858'), close = true, callBack = function ( _ftObj )
			--更换
			self:jumpToChange()
		end},{title = getLang('9711839'), close = true, callBack = function ()
			--升级
			local FTNewLevelUp = Drequire('game.formationTrain.new.main.FTNewLevelUp')
			local view = FTNewLevelUp:create(self.info)
			PopupViewController:addPopupView(view)
		end}, {title = getLang('9711838'), close = true, callBack = function ( _ftObj )
			--合成
			if not self.control:canMerge(_ftObj) then
				return;
			end
			local FTNewMergeView = Drequire('game.formationTrain.new.main.FTNewMergeView')
			PopupViewController:addPopupInView(FTNewMergeView:create(_ftObj))
		end}}, title = getLang('9711885')})
		local upState = not string.isNilOrEmpty(self.info.nextEffect)
		view:setButtonStateByIdx(3, upState)
		PopupViewController:addPopupView(view)
	else
		self:jumpToChange()
	end
end

function FTNewPositionItem:onUpgrage( ball )
	-- 升级
	if not self.info then
		return
	end
	if not ball then
		return
	end
	if ball.uuid == self.info.uuid then
		self:setNormalPros({name_level = self.ui.m_name}, self.info)
	end
end
function FTNewPositionItem:onReset( goods, ball )
	-- 重置
	self:onUpgrage(ball)
end
function FTNewPositionItem:onEnter()
	gNotifierCenter:listen(Events.FormationTrainUpgrage, self.onUpgrage, self)
	gNotifierCenter:listen(Events.FormationTrainReset, self.onReset, self)--重置
end

function FTNewPositionItem:onExit()
	gNotifierCenter:ignore(Events.FormationTrainUpgrage, self.onUpgrage, self)
	gNotifierCenter:ignore(Events.FormationTrainReset, self.onReset, self)--重置
end


return FTNewPositionItem