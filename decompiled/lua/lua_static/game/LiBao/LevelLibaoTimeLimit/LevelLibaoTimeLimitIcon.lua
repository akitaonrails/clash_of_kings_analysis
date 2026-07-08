-- @Author:fenghaibin 
-- @Date: 2021-09-23
-- @Description: 城堡等级时间限制礼包 入口

local LevelLibaoTimeLimitIcon = class("LevelLibaoTimeLimitIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local UpdateActTag = 1
function LevelLibaoTimeLimitIcon.create(iconSize, contentSize)
	local view = LevelLibaoTimeLimitIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function LevelLibaoTimeLimitIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:initUI()
    self:getMgrIns():reqData()
	return true
end

function LevelLibaoTimeLimitIcon:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.LiBao.LevelLibaoTimeLimit.LevelLibaoTimeLimitMgr").getInstance()
    end
    return self.m_mgrIns
end

function LevelLibaoTimeLimitIcon:onEnter()
	local function callback()
		if self:getMgrIns():isOpen() then
			self:getMgrIns():parseData()
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, GOLDEXCHANGE_LIST_CHANGE)
	self:getMgrIns():getEvent('refreshLevelLibao'):add(self.updateUI,self)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, msg_lua_pack_down)
end

function LevelLibaoTimeLimitIcon:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, GOLDEXCHANGE_LIST_CHANGE)
	self:getMgrIns():getEvent('refreshLevelLibao'):remove(self.updateUI,self)
	CCSafeNotificationCenter:unregisterScriptObserver(self, msg_lua_pack_down)
end

function LevelLibaoTimeLimitIcon:initUI()
	local iconSize = self:getContentSize()
	local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(iconSize.width*0.5, iconSize.height*0.5)
	self:addChild(bg)
end

function LevelLibaoTimeLimitIcon:updateUI( )
	self:setVisible(false)
    self:tryCleanUpdateAct()
    local exchangeDataTbl = self:getMgrIns():getCurAllLibaoData()
	if self:getMgrIns():isOpen() and not table.isNilOrEmpty(exchangeDataTbl) then
		local firstExchage = exchangeDataTbl[1]
		if self.m_box then
			if not self.m_isDownloading and self.m_lastExchange and self.m_lastExchange.id == firstExchage.id then
				self:setVisible(true)
				return
			end
			self.m_box:removeFromParent()
		end
		self:checkResourceDownLoad(firstExchage)
		ModifyLibaoMgrInst:onLibaoReady(  )
		local endTime = atoi(self:getMgrIns():getCurDataMem('time')) / 1000
		local box = Drequire("game.LiBao.LibaoExchangeCommonIcon").createByGiftList(exchangeDataTbl, true, endTime)
		if box then
			self:setVisible(true)
			self:addChild(box)
            local iconSize = self:getContentSize()
			box:setPosition(cc.p(iconSize.width * 0.5 + 10, iconSize.height * 0.5))
            
            local delayTime = endTime-getTimeStamp()
            delayTime = delayTime > 0 and delayTime or 0
            local tAct = cc.Sequence:create(utils.getDelayAction( delayTime + 1, function ( )
                self:updateUI()
            end ))
            tAct:setTag(UpdateActTag)
            self:runAction(tAct)
		end
		self.m_box = box
		self.m_lastExchange = firstExchage
	end
end

function LevelLibaoTimeLimitIcon:tryCleanUpdateAct( )
	if self:getActionByTag(UpdateActTag) then
		self:stopActionByTag(UpdateActTag)
	end
end

function LevelLibaoTimeLimitIcon:touchEvent()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    local exchangeDataTbl = self:getMgrIns():getCurAllLibaoData()
    if self:getMgrIns():isOpen() and not table.isNilOrEmpty(exchangeDataTbl) then
        local mergeLibaoList =  ModifyLibaoMgrInst:_mergeGroupData(exchangeDataTbl)
        local view = myRequire("game.LiBao.LibaoCommonPopupView"):create(mergeLibaoList)
        PopupViewController:call("addPopupView", view)
    end
end

function LevelLibaoTimeLimitIcon:onSceneChanged(sceneId)
	if self:getMgrIns():isOpen() and self:isVisible() == false then
		self:updateUI()
	end
end

function LevelLibaoTimeLimitIcon:checkResourceDownLoad( itemData )
    -- 同步下载礼包资源
    if isFunOpenByKey("gift_sync_res") then
        if string.isNilOrEmpty(itemData.popup_image) == false and string.isNilOrEmpty(itemData.md5) == false then
            if LiBaoController:getInstance():call("checkGiftFilesOk", itemData.popup_image, itemData.md5, itemData.type) == false then
				LuaController:call("luaUpdateNewResource", itemData.popup_image, itemData.md5, 3)
				self.m_isDownloading = true
			else
				self.m_isDownloading = false
            end
        end
    end
end

return LevelLibaoTimeLimitIcon