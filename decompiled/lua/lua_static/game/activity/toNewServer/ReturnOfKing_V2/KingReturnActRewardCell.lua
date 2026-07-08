local KingReturnActRewardCell = class("KingReturnActRewardCell",
	function ( )
		return cc.TableViewCell:create()
end)

KingReturnActRewardCell.__index = KingReturnActRewardCell

function KingReturnActRewardCell:create( )
	local cell = KingReturnActRewardCell.new()
	Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnActRewardCell_ui"):create(cell)
	if cell:initView() then
		return cell
	end
end

function KingReturnActRewardCell:initView()
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
    self.ui.m_desLabel:setString(getLang("180067"))--限购一次
	self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    -- self.ui.m_TitleLabel:setString(getLang('104974'))--点击领取  
    if DynamicResourceController2:call("checkDynamicResource", "king_return_face") == true then		
		local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_gold_new.png")
		if frame then
			self.ui.m_iconGold:setSpriteFrame(frame)
        end
    end 
	return true
end

function KingReturnActRewardCell:refreshCell(info, idx)
	dump(info,"hxq info is")
	self.parent = info.parent
	self.rewardId = info.rewardId
	self.itemId = info.itemId
	self.price = info.price
	self.picture = info.picture
	--self.gold = info.gold
    self.value = info.value
    self.title = info.giftName
    self.leftTime = info.leftTime
    self.params = {showType = "xml",itemId = self.itemId, reward = self.rewardId, value = self.value,price = self.price, leftTime = self.leftTime}
    self.ui.m_desLabel:setString(getLang("4250064", tostring(self.leftTime)))
	self.ui.m_goldNode:setVisible(false)
    if self.title then
        self.ui.m_TitleLabel:setString(getLang(self.title))
    end
    -- self.ui.m_TitleLabel:setString(getLang('4249620')) --价格
    self.ui.m_dollarLabel:setString('$'..self.price)

    if tonumber(self.price) < tonumber(self.parent.ownGold) then
        self.ui.m_shelterLayer:setVisible(false)
    else
        self.ui.m_shelterLayer:setVisible(true)
    end
    --需求改了。。。不遮掩
    self.ui.m_shelterLayer:setVisible(false)
    self:setPictureFrame()
    self:setParticleNode()
    self:setReward()
end

function KingReturnActRewardCell:setReward()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        for _, reward in ipairs(rewardData) do
            if reward.type == "5" then
                self.ui.m_getGoldNumText:setString(CC_CMDITOA(atoi(reward.value)))
                self.ui.m_goldNode:setVisible(true)
                self.params.gold = reward.value
            end
        end

        if self.params.gold then
            local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("c513_lbv4_gold.png")
            if sf then self.ui.m_iconGold:setDisplayFrame(sf) end
        else
            local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("c513_lbv4_dollar.png")
            if sf then self.ui.m_iconGold:setDisplayFrame(sf) end
        end
    end
end

function KingReturnActRewardCell:setParticleNode( )	        
    local filePath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = filePath .. "skinparticle/gold_flash_light.json"
    local atlas = filePath .. "sk_gold_flash_light.atlas"      
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then
            self.ui.m_particleNode:removeAllChildren()
            animationObj:setToSetupPose()
            --不可见区域的骨骼动画不刷新问题
            animationObj:setContentSize(cc.size(300,9999))
            animationObj:setAnimation(0, "dj", true)
            animationObj:setPosition(ccp(0,-60))
            self.ui.m_tips2Label:setVisible(false) 
            self.ui.m_particleNode:addChild(animationObj)      
            local spr = CCLoadSprite:call("createSprite", "spr_dollor.png")
            if spr then
                spr:setPosition(ccp(-35,17))
                self.ui.m_particleNode:addChild(spr)
                spr:setScale(0.4)
                spr:setRotation(-45)
            end 
            local label1 = CCLabelIF:call("create","")
            label1:call("setString","$"..self.price)
            label1:call("setFontSize",23)
            label1:setRotation(-45)
            label1:setColor(cc.c3b(255,237,55))
            label1:setPosition(ccp(-10,40))
            local label2 = CCLabelIF:call("create","")
            label2:call("setString",getLang("115018"))
            label2:call("setFontSize",23)
            label2:setRotation(-45)
            label2:setColor(cc.c3b(255,237,55))
            label2:setPosition(ccp(-10,0))
            self.ui.m_particleNode:addChild(label1)     
            self.ui.m_particleNode:addChild(label2)
        end
    end

end

function KingReturnActRewardCell:setRewardState( )
	self.discountCtl = self.parent.discountCtl

end


function KingReturnActRewardCell:setPictureFrame( )
	local popImg = self.picture
    -- dump(popImg,"hxq popImg is")
    -- 背景图
    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage == "zh_CN" then
        curLanguage = "CN"
    elseif curLanguage == "zh_TW" then
        curLanguage = "TW"
    else
        curLanguage = string.upper(curLanguage)
    end

    local frame
    if curLanguage then
        local cfg_file = self.rootPath .. "/resources/"..popImg.."_localize.lua"
        local localizeList = nil
        if cc.FileUtils:getInstance():isFileExist(cfg_file) then
            localizeList = require("resources/"..popImg.."_localize.lua")
        end
        if localizeList then
            if localizeList[curLanguage] then
                loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize".. localizeList[curLanguage] ..".plist")
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_localize"..localizeList[curLanguage]..".png")
            end
        else
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg")
            if frame == nil then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png")
            end
        end
    end

    --IOS
    if isIOS() then
        if not frame then
            --LiBao_wenmingjiejing_CN_view_v4
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_"..curLanguage..".plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png");
            end
        end
        if not frame then
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_default.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_view_v4.png");
            end
        end
    end

    --Android
    if isAndroid() then
        if not frame then
            --LiBao_wenmingjiejing_CN_view_v4
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_"..curLanguage.."_a.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_a_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_a_view_v4.png");
            end
        end
        if not frame then
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_default_a.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_a_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_a_view_v4.png");
            end
        end
    end

    if not frame then
        loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize.plist")
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.jpg");
        if nil == frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.png");
        end
    end
    
    if not frame then
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbv4_morentu.png")
    end

    if not frame then
        -- 再为空取默认图片
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
    end

    self.ui.m_titleSpr:setSpriteFrame(frame)
end

function KingReturnActRewardCell:onTouchBegan(x, y)
	self.m_touchPos = ccp(x,y)
	if not self:isVisible(true) then
		return false
	end
	if isTouchInside(self.parent.ui.m_listTableView,x,y) and isTouchInside(self.ui.m_touchNode, x, y) then
    	self.m_isMove = false
    	return true
    end
    return false

end
function KingReturnActRewardCell:onTouchMoved(x, y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		local dis = math.abs(self.m_touchPos.y - y)
		if dis > 30 then
    		self.m_isMove = true
    	end
    end
end

function KingReturnActRewardCell:onTouchEnded(x, y)
	if self.m_isMove == false and isTouchInside(self.ui.m_touchNode, x, y) then	
        local isBuy = 0
        if tonumber(self.parent.ownGold) >= tonumber(self.price) then
            isBuy  = 1
        end	
		local view = Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoShowView"):create(self.params,isBuy)
		PopupViewController:addPopupView(view)
		-- CCCommonUtilsForLua:call("flyHint","","","123")
	end
end

function KingReturnActRewardCell:onEnter()
    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.rewardId and self.rewardId  == rewardId then
            self:setReward()
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function KingReturnActRewardCell:onExit( )
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
return KingReturnActRewardCell