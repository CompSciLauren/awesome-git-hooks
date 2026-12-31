#!/usr/bin/env bats

setup() {
    # Use a throwaway repository so the hook never touches this clone's .git
    REPO="$BATS_TEST_TMPDIR/repo"
    mkdir -p "$REPO"
    cd "$REPO"
    git init -q .

    export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
    export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

    git commit -q --allow-empty -m "initial"

    # install/enable hook
    cp -f "$BATS_TEST_DIRNAME/../post-checkout-hooks/new-branch-alert.hook" .git/hooks/post-checkout
    chmod 0755 .git/hooks/post-checkout
}

teardown() {
    cd "$BATS_TEST_DIRNAME/.."
}

@test "new branch alert fires for a branch name starting with a number" {
    git checkout -q -b 15-styleborder

    subject=$(git log -1 --format=%s)
    if [ "$subject" != "Created branch 15-styleborder" ]; then
        echo "expected commit subject 'Created branch 15-styleborder' but got '$subject'" >&2
        false
    fi
}

@test "new branch alert fires without errors when branching from a detached HEAD" {
    git checkout -q --detach
    run git checkout -q -b detached-new
    [ "$status" -eq 0 ]
    [[ "$output" != *"unary operator"* ]]

    subject=$(git log -1 --format=%s)
    [ "$subject" = "Created branch detached-new" ]
}

@test "new branch alert fires for a branch name ending with a number" {
    git checkout -q -b styleborder-15

    subject=$(git log -1 --format=%s)
    if [ "$subject" != "Created branch styleborder-15" ]; then
        echo "expected commit subject 'Created branch styleborder-15' but got '$subject'" >&2
        false
    fi
}
