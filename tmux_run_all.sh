#!/bin/bash

# Session名稱不能包含英文句點 .
SESSION="free5gc-4_2"
BASE_DIR="/src/free5gc"

# 檢查 Session
tmux has-session -t $SESSION 2>/dev/null

if [ $? != 0 ]; then
  # 注意：使用 -c 指定目錄，指令改用相對路徑較簡潔
  
  # 1. 建立 Session，使用 bash -c 確保程式結束後視窗不關閉

  # 核心樞紐。所有 NF 啟動後都要向 NRF 註冊，沒它其他人都找不到彼此。
  tmux new-session -d -s $SESSION -n "NRF" -c "$BASE_DIR" "bash -c './bin/nrf -c ./config/nrfcfg.yaml; exec bash'"

  # 2. 建立其他視窗

  # 資料層。處理用戶訂閱與認證，AMF 啟動時會需要與其交互。
  tmux new-window -t $SESSION -n "UDR" -c "$BASE_DIR" "bash -c './bin/udr -c ./config/udrcfg.yaml; exec bash'"
  tmux new-window -t $SESSION -n "UDM" -c "$BASE_DIR" "bash -c './bin/udm -c ./config/udmcfg.yaml; exec bash'"
  tmux new-window -t $SESSION -n "AUSF" -c "$BASE_DIR" "bash -c './bin/ausf -c ./config/ausfcfg.yaml; exec bash'"

	# 策略與切片。提供網路切片與政策控管支援。
  tmux new-window -t $SESSION -n "PCF" -c "$BASE_DIR" "bash -c './bin/pcf -c ./config/pcfcfg.yaml; exec bash'"
  tmux new-window -t $SESSION -n "NSSF" -c "$BASE_DIR" "bash -c './bin/nssf -c ./config/nssfcfg.yaml; exec bash'"

	# 接入管理。負責處理來自基地台（gNB）的接入請求。
  tmux new-window -t $SESSION -n "AMF" -c "$BASE_DIR" "bash -c './bin/amf -c ./config/amfcfg.yaml; exec bash'"
  tmux new-window -t $SESSION -n "SMF" -c "$BASE_DIR" "bash -c './bin/smf -c ./config/smfcfg.yaml; exec bash'"

	# 用戶面。最後啟動，負責實際的資料轉發。
  tmux new-window -t $SESSION -n "UPF" -c "$BASE_DIR" "bash -c './bin/upf -c ./config/upfcfg.yaml; exec bash'"
  
  # WebConsole 是管理用戶資料（Subscriber data）最直觀的方式
  tmux new-window -t $SESSION -n "Web" -c "$BASE_DIR/webconsole" "bash -c './bin/webconsole -c ./config/webuicfg.yaml; exec bash'"

  #
  tmux new-window -t $SESSION -n "gnb" -c "$BASE_DIR/../UERANSIM" "bash -c './build/nr-gnb -c ./config/free5gc-gnb.yaml; exec bash'"

  sleep 3
  tmux new-window -t $SESSION -n "ue" -c "$BASE_DIR/../UERANSIM" "bash -c './build/nr-ue -c ./config/free5gc-ue.yaml; exec bash'"

  sleep 3
  tmux new-window -t $SESSION -n "ping" -c "$BASE_DIR" "bash -c 'ping -I uesimtun0 8.8.8.8; exec bash'"

  tmux new-window -t $SESSION -n "tcpdump-uesimtun0" -c "$BASE_DIR" "bash -c 'tcpdump -i uesimtun0 -n; exec bash'"
  tmux new-window -t $SESSION -n "tcpdump-upfgtp" -c "$BASE_DIR" "bash -c 'tcpdump -i upfgtp -n; exec bash'"
fi

# 進入 Session
tmux attach-session -t $SESSION
