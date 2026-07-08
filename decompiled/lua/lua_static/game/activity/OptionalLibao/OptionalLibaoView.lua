-- @Author:fenghaibin 
-- @Date: 2020-12-17
-- @Description: 自选礼包活动 主页面

local OptionalLibaoView = class("OptionalLibaoView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local CHOOSE_NUM = 4
function OptionalLibaoView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalLibaoView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onClickBtnBuy"})
	self:initView()
end

function OptionalLibaoView:initView()
    self.ui.m_limitDes:setString(getLang('351156', 1))
    self.ui.m_buyOverTxt:setString(getLang('351155'))
    CCLoadSprite:call("loadDynamicResourceByName", "LibaoGaiBanV1_face")
    self.m_selectEvent = utils.getEventClass():new()
    self.m_selectEvent:add(self.refreshSelect,self)
    self:initTableView()
    self:initParticle( )

    local tabTextTbl = { "9480012","9480011","9480032" }
    local tabSprTbl = { }
    local id = self:getMgrIns():getActId()
    local tabTextStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", id, "page_text")
    if not string.isNilOrEmpty(tabTextStr) then
        if string.find(tabTextStr,';') then
            local text_tbl = string.splitNSep(tabTextStr, "|;")
            for k,v in ipairs(text_tbl) do
                tabTextTbl[k] = getLang(v[2])
                tabSprTbl[k] = v[1] .. '.png'
            end
        else
            local text_tbl = string.split(tabTextStr, "|")
            for k,v in ipairs(text_tbl) do
                tabTextTbl[k] = getLang(v)
            end
        end
    end
    self.m_switchNames = tabTextTbl
    self.m_switchSprs = tabSprTbl

    self:getMgrIns():getInitViewEventEvent():add(self.updateView,self)
    self:getMgrIns():getRefreshViewEvent():add(self.refreshBoxItem,self)
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    self:getMgrIns():reqData()
    -- self:updateView()
    return true
end

function OptionalLibaoView:initParticle( )
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particles={"landian","guangyun"}
    for k,v in pairs(particles) do
        local nodeName = 'm_curBoxAnim' .. tostring(k)
        self.ui[nodeName]:removeAllChildren()
        local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
        if particle then 
            particle:setContentSize(cc.size(99999,99999))
            self.ui[nodeName]:addChild(particle)
        end
    end

    local sunParticle = ParticleController:call("createParticleForLua", plistPath.."shine_01.plist")
    if sunParticle then 
        sunParticle:setContentSize(cc.size(99999,99999))
        self.ui.m_sunNode:addChild(sunParticle)
    end
end

function OptionalLibaoView:updateView(data)
    self.m_data = data
    self:setSwitch()
end

function OptionalLibaoView:setSwitch()
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / (#self.m_switchNames > 3 and 3.2 or #self.m_switchNames)
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
        size_cfg={sw,60,bw},parKey="OptionalLibao"},handler(self,self.toggleIdx))
        if not table.isNilOrEmpty(self.m_switchSprs) then
            local btns = touchGroup.m_btns
            for k,v in ipairs(btns) do
                local labelOri = v.m_btnTxt
                if labelOri then
                    labelOri:setString("")
                    local ori_size = labelOri:getDimensions()
                    local pos_x, pos_y = labelOri:getPosition()
                    local label = cc.LabelTTF:create("", "Helvetica", 18)
                    label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
                    label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
                    label:setPosition(ccp(pos_x + 35, pos_y))
                    label:setDimensions(cc.size(ori_size.width - 50 ,0))
                    label:setString(self.m_switchNames[k])
                    label:setContentSize(cc.size(bw, 60))
                    v:addChild(label)

                    local sprName = self.m_switchSprs[k]
                    local tPic,isdef = utils.getSafeSprite(sprName,"ICON_tanhao01.png")
                    if not isdef then
                        tPic:setScale(0.5)
                        v:addChild(tPic)
                        tPic:setPosition(ccp(35, pos_y))
                    end
                end
            end
        end
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function OptionalLibaoView:toggleIdx( switchIdx )
    self.curSwitchIdx = switchIdx
    self:refreshView()
end

function OptionalLibaoView:refreshView()
    self.selectIdx = 0 
    local function callback(idx)
        return self.selectIdx == tonumber(idx)
    end
    local curType = tostring( self.curSwitchIdx )
    local cellListData = self:getMgrIns():getBoxInfoByType(curType)
    for k,v in ipairs(cellListData) do
        v.selectEvent = self.m_selectEvent
        v.selectCb = callback
        v.boxSprName = table.concat({'OptionalLibaoBox', k, '.png'}) 
    end
    self:setTableViewDataSource("m_contentTable", cellListData)

    self:refreshBoxItem()
end

function OptionalLibaoView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.OptionalLibao.OptionalLibaoCell", 
		cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
        6, "OptionalLibaoCell")
end

function OptionalLibaoView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function OptionalLibaoView:refreshSelect(tbl)
    self.selectIdx = tonumber(tbl.index)
    self:refreshBoxItem()
end

function OptionalLibaoView:refreshBoxItem()
    local curType = tostring( self.curSwitchIdx )
    local cellListData = self:getMgrIns():getBoxInfoByType(curType)
    local curBoxIdx = self.selectIdx + 1
    local boxData = cellListData[curBoxIdx]

    local libaoId = boxData.exchangeId
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(libaoId)
    local isCanBuy = false
    if table.isNilOrEmpty(itemData) or boxData.isBuy == '1' then
        local btnStr = boxData.isBuy == '1' and getLang('169108') or getLang('5600250')  --5600250=未获取
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, btnStr)
        self.ui.m_btnBuy:setEnabled(false)
    else
        isCanBuy = true
        self.exchangeData = itemData
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, newPrice)
        self.ui.m_btnBuy:setEnabled(true)
    end

    self.m_chooseNodeTbl = {}
    for i = 1, CHOOSE_NUM do
        local itemDataName = 'itemInfo' .. i
        local chooseDataStr = boxData[itemDataName]
        local selectDataName = 'userItem' .. i
        local selectDataStr = boxData[selectDataName]
        if string.isNilOrEmpty(chooseDataStr) then
            return 
        end
        local chooseData = string.splitNSep(chooseDataStr, '|;')
        local selectData = {}
        if boxData.isBuy == '1' and not string.isNilOrEmpty(selectDataStr) then
            selectData = string.split(selectDataStr, ';')
        end
        local nodeName = 'm_chooseNode' .. tostring(i)
        local params = {
            ['chooseData'] = chooseData,
            ['selectData'] = selectData,
            ['curType'] = curType,
            ['curBoxIdx'] = curBoxIdx,
            ['itemIdx'] = i,
            ['exchangeId'] = boxData.exchangeId,
            ['isCanBuy'] = isCanBuy
        }
        self.ui[nodeName]:removeAllChildren()
        local chooseNode = Drequire('game.activity.OptionalLibao.OptionalLibaoNode'):create(params)
        if chooseNode then
            self.ui[nodeName]:addChild(chooseNode)
            table.insert(self.m_chooseNodeTbl, chooseNode)
        end
    end 

    local localBoxData = self:getMgrIns():getLocalBoxData(curType, curBoxIdx)
    self.ui.m_curBoxPic:removeAllChildren()
    if isCanBuy and table.isNilOrEmpty(localBoxData) then
        self.ui.m_bottomSpr:setColor(cc.c3b(200, 200, 200))
        local tPic1 = CCLoadSprite:call("createSprite", 'OptionalLibao_midbox.png')
        local tPic2 = CCLoadSprite:call("createSprite", 'OptionalLibao_midbox.png')
        if tPic1 and tPic2 then
            tPic1:setBlendFunc(cc.blendFunc(gl.ONE, gl.DST_ALPHA))
            tPic1:setOpacity(128)
            tPic2:setOpacity(128)
            self.ui.m_curBoxPic:addChild(tPic2)
            self.ui.m_curBoxPic:addChild(tPic1)
        end
        self.ui.m_curBoxAnim1:setVisible(true)
        self.ui.m_curBoxAnim2:setVisible(false)
    else
        self.ui.m_bottomSpr:setColor(cc.c3b(255, 255, 255))
        local sprName = table.concat({'OptionalLibaoBox', curBoxIdx, '.png'}) 
        local tPic,isdef = utils.getSafeSprite(sprName,"OptionalLibaoBox1.png")
        if not isdef then
            self.ui.m_curBoxPic:addChild(tPic)
        end
        self.ui.m_curBoxAnim1:setVisible(false)
        self.ui.m_curBoxAnim2:setVisible(true)
    end
end

function OptionalLibaoView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalLibao.OptionalLibaoMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function OptionalLibaoView:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.refreshBoxItem,self)
    self:getMgrIns():getInitViewEventEvent():remove(self.updateView,self)
end

function OptionalLibaoView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self:updateTimer()
    local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "351153"
    end
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function OptionalLibaoView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function OptionalLibaoView:payFinished()
    self:getMgrIns():reqData(true)
end

function OptionalLibaoView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("351157")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function OptionalLibaoView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function OptionalLibaoView:onClickBtnBuy( pSender)
    if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
    if self.exchangeData then
        local haveNotSet = false
        for i = 1, CHOOSE_NUM do
            local _node = self.m_chooseNodeTbl[i]
            if not _node:checkHaveSetItem() then
                haveNotSet = true
                _node:blinkNode()
            end
        end
        if haveNotSet then
            return
        end
		LiBaoController.getInstance():callPayment(self.exchangeData.id)
	end
end

return OptionalLibaoView