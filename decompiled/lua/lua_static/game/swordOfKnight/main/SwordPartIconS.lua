-- @Author: yanwei
-- @Date:   2020-09-18 10:13:46
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-10-14 11:44:29
-- 石中剑的icon
--图片名
local IconName = {
	'icon_heart_of_humbleness',
	'icon_heart_of_honest',
	'icon_heart_of_compassion',
	'icon_heart_of_heroic',
	'icon_heart_of_justice',
	'icon_heart_of_sacrifice',
	'icon_heart_of_honor',
	'icon_heart_of_soul',
}
local ItemName = {
	'52015012',--=谦卑之心
	'52015013',--=诚实之心
	'52015014',--=怜悯之心
	'52015015',--=英勇之心
	'52015016',--=公正之心
	'52015017',--=牺牲之心
	'52015018',--=荣誉之心
	'52015019',--=灵魂之心
}
local SwordPartIconBase = Drequire('game.swordOfKnight.main.SwordPartIconBase')
local SwordPartIconS = class('SwordPartIconS', SwordPartIconBase)
function SwordPartIconS:ctor()
	SwordPartIconBase.ctor(self)
	CCBLoadFile('SOKSwordPartIconS', self)
	self:initNode()
end

function SwordPartIconS:initNode(  )
	self:registerLifeHandler()
	self.callback = nil
end

function SwordPartIconS:refresh( info )
    -- 刷新界面
    self.info = info
    local pos = tonumber(info.pos)
    local sf = CCLoadSprite:call("getSF",IconName[pos]..'.png')
    self.m_spr_icon:setSpriteFrame(sf)
    local name = getLang(ItemName[pos])
    local lv = info.level
    self.m_name:setString(name..' Lv.'..lv)

    self:updateActive()
end

function SwordPartIconS:updateActive(  )
	-- 激活显示
	self.m_sprActive:setVisible(self.info.active == '1')
end

function SwordPartIconS:setCallBack( callback )
	-- 设置点击的回调
	self.callback = callback
end

function SwordPartIconS:onClickSelf(  )
	if self.callback then
		self.callback()
		return
	end
	--石中剑升级
    local view = Drequire("game.swordOfKnight.main.SOKSPartInfoView").new(tonumber(self.info.pos))
    if view then
        PopupViewController:addPopupView(view)
    end 
end

function SwordPartIconS:onEnter(  )
	
end

function SwordPartIconS:onExit(  )
	
end

function SwordPartIconS:getItemName( pos )
	return ItemName[tonumber(pos)]
end

function SwordPartIconS:getItemIcon( pos )
	return IconName[tonumber(pos)]
end

return SwordPartIconS